import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { capture, grant, hold, partnerPayout, partnerShare } from '../src/ledger/postings';

/** Spec partner-mode: the partner's home — own stations only, share of the latest closed month. */
describe('partner dashboard (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let ledger: LedgerService;
  let partnerA: string;
  let partnerB: string;
  let client: string;
  let admin: string;
  let idA: string;

  const get = (token: string, query = '') =>
    request(app.getHttpServer()).get(`/v1/partner/dashboard${query}`).set('Authorization', `Bearer ${token}`);

  /** A session on `stationId` that charged `cost` tiyn for `energyWh`, settled now. */
  const charged = async (stationId: string, userId: string, cost: bigint, energyWh: number) => {
    const connector = await prisma.connector.findFirstOrThrow({ where: { stationId } });
    const s = await prisma.chargingSession.create({
      data: {
        stationId,
        connectorId: connector.id,
        userId,
        idempotencyKey: crypto.randomUUID(),
        idTag: 'T',
        status: 'completed',
        limitAmount: cost,
        energyWh,
      },
    });
    await ledger.post({ idempotencyKey: `grant:${s.id}`, kind: 'adjustment', entries: grant(userId, cost) });
    await ledger.post({ idempotencyKey: `session:${s.id}:hold`, kind: 'hold', entries: hold(userId, cost) });
    await ledger.post({
      idempotencyKey: `session:${s.id}:settle`,
      kind: 'capture',
      entries: capture(userId, cost, cost),
    });
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    ledger = app.get(LedgerService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
    const user = (phone: string, role: 'admin' | 'partner' | 'client') => prisma.user.create({ data: { phone, role } });
    const [a, b, driver, boss] = await Promise.all([
      user('+77005570001', 'partner'),
      user('+77005570002', 'partner'),
      user('+77005570003', 'client'),
      user('+77005570004', 'admin'),
    ]);
    idA = a.id;
    const station = async (number: number, partnerId: string | null, online: boolean) =>
      (
        await prisma.station.create({
          data: {
            number,
            name: `D${number}`,
            lat: 43.2,
            lon: 76.9,
            ocppId: `DSH-${number}`,
            pricePerKwh: 10_000n,
            online,
            partnerId,
            partnerRateBp: partnerId ? 5000 : null,
            connectors: { create: [{ ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 }] },
          },
        })
      ).id;
    const [a1, a2, b1, zeus] = await Promise.all([
      station(1, a.id, true),
      station(2, a.id, false),
      station(3, b.id, true),
      station(4, null, true),
    ]);
    await charged(a1, driver.id, 1_000_000n, 10_000);
    await charged(a2, driver.id, 500_000n, 5_000);
    await charged(b1, driver.id, 7_000_000n, 70_000);
    await charged(zeus, driver.id, 9_000_000n, 90_000);
    // Closed months of A: October and November (two stations); the dashboard shows November.
    const closed = async (stationId: string, month: string, share: bigint) => {
      await prisma.partnerAccrual.create({
        data: {
          stationId,
          month: new Date(`${month}-01`),
          partnerId: a.id,
          revenue: share * 2n,
          opex: 0n,
          rateBp: 5000,
          share,
          closedBy: a.id,
        },
      });
      await ledger.post({
        idempotencyKey: `partner:${stationId}:${month}:share`,
        kind: 'partner_share',
        entries: partnerShare(a.id, share),
      });
    };
    await closed(a1, '2026-10', 100n);
    await closed(a1, '2026-11', 3_000_000n);
    await closed(a2, '2026-11', 1_000_000n);
    await ledger.post({
      idempotencyKey: 'partner:x:payout:1',
      kind: 'partner_payout',
      entries: partnerPayout(a.id, 100n),
    });
    const jwt = app.get(JwtService);
    partnerA = await jwt.signAsync({ sub: a.id, role: 'partner' });
    partnerB = await jwt.signAsync({ sub: b.id, role: 'partner' });
    client = await jwt.signAsync({ sub: driver.id, role: 'client' });
    admin = await jwt.signAsync({ sub: boss.id, role: 'admin' });
  });

  afterAll(() => app.close());

  it('today by default: own stations only; latest closed month share; owed after payouts', async () => {
    const d = (await get(partnerA).expect(200)).body;
    expect(d).toMatchObject({
      revenue: 1_500_000,
      sessions: 2,
      energyWh: 15_000,
      closedMonth: '2026-11',
      partnerShare: 4_000_000,
      owed: 4_000_000,
      stationsOnline: 1,
      stationsTotal: 2,
    });
    expect(new Date(d.from).getTime()).toBeLessThanOrEqual(Date.now());
  });

  it('week and month include today; bad period → 400', async () => {
    for (const p of ['week', 'month']) {
      expect((await get(partnerA, `?period=${p}`).expect(200)).body).toMatchObject({ revenue: 1_500_000, sessions: 2 });
    }
    await get(partnerA, '?period=year').expect(400);
  });

  it('another partner sees only theirs, no closed months; client 403 (rule 3)', async () => {
    expect((await get(partnerB).expect(200)).body).toMatchObject({
      revenue: 7_000_000,
      sessions: 1,
      closedMonth: null,
      partnerShare: 0,
      owed: 0,
      stationsTotal: 1,
    });
    await get(client).expect(403);
  });

  it('admin sees the same as the partner; not a partner → 404; partner and client 403', async () => {
    const adminGet = (token: string, id: string, query = '') =>
      request(app.getHttpServer())
        .get(`/v1/admin/partners/${id}/dashboard${query}`)
        .set('Authorization', `Bearer ${token}`);
    const own = (await get(partnerA, '?period=week').expect(200)).body;
    expect((await adminGet(admin, idA, '?period=week').expect(200)).body).toEqual(own);
    await adminGet(admin, idA, '?period=year').expect(400);
    await adminGet(admin, crypto.randomUUID()).expect(404);
    await adminGet(partnerA, idA).expect(403);
    await adminGet(client, idA).expect(403);
  });
});
