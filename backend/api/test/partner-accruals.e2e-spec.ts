import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { account, capture, grant, hold } from '../src/ledger/postings';
import { parseMonth } from '../src/partners/month';
import { PartnerAccrualsService } from '../src/partners/partner-accruals.service';

/** Spec partner-mode «Расчёт выплат партнёру»: opex by item, month close, share in the ledger. */
describe('partner accruals (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let ledger: LedgerService;
  let admin: string;
  let adminId: string;
  let partnerA: string;
  let partnerAId: string;
  let partnerB: string;
  let client: string;
  let own: string;
  let empty: string;
  let zeus: string;
  // The month that is running now (Almaty): settled sessions land in it.
  const now = new Date(Date.now() + 5 * 3600_000).toISOString().slice(0, 7);
  const after = new Date(parseMonth(now)!.to.getTime() + 3600_000);

  const http = (token: string, method: 'get' | 'post' | 'delete', path: string) =>
    request(app.getHttpServer())[method](`/v1${path}`).set('Authorization', `Bearer ${token}`);
  const month = (station: string, tail = '') => `/admin/stations/${station}/months/${now}${tail}`;

  /** A session on `stationId` that charged `cost` tiyn: hold + settle, as SessionsService posts them. */
  const charged = async (stationId: string, userId: string, cost: bigint) => {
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
    const [adm, a, b, driver] = await Promise.all([
      user('+77005550001', 'admin'),
      user('+77005550002', 'partner'),
      user('+77005550003', 'partner'),
      user('+77005550004', 'client'),
    ]);
    const station = async (number: number, partnerId: string | null) =>
      (
        await prisma.station.create({
          data: {
            number,
            name: `A${number}`,
            lat: 43.2,
            lon: 76.9,
            ocppId: `ACC-${number}`,
            pricePerKwh: 10_000n,
            partnerId,
            partnerRateBp: partnerId ? 5000 : null,
            connectors: { create: [{ ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 }] },
          },
        })
      ).id;
    [own, empty, zeus] = await Promise.all([station(1, a.id), station(2, a.id), station(3, null)]);
    // Customer example: 600 000 ₸ revenue (two sessions), and one on another station that must not count.
    await charged(own, driver.id, 40_000_000n);
    await charged(own, driver.id, 20_000_000n);
    await charged(zeus, driver.id, 5_000_000n);
    const jwt = app.get(JwtService);
    adminId = adm.id;
    partnerAId = a.id;
    admin = await jwt.signAsync({ sub: adm.id, role: 'admin' });
    partnerA = await jwt.signAsync({ sub: a.id, role: 'partner' });
    partnerB = await jwt.signAsync({ sub: b.id, role: 'partner' });
    client = await jwt.signAsync({ sub: driver.id, role: 'client' });
  });

  afterAll(() => app.close());

  it('open month: revenue of the station only, share previewed at the current rate', async () => {
    const m = (await http(admin, 'get', month(own)).expect(200)).body;
    expect(m).toMatchObject({ month: now, revenue: 60_000_000, opexTotal: 0, partnerRateBp: 5000 });
    expect(m).toMatchObject({ partnerShare: 30_000_000, closed: false, closedAt: null });
  });

  it('opex by item: added, deleted, audited; validation and unknown ids', async () => {
    await http(admin, 'post', month(own, '/opex')).send({ item: 'Реклама', amount: 5_000_000 }).expect(201);
    const m = (
      await http(admin, 'post', month(own, '/opex')).send({ item: 'Обслуживание', amount: 20_000_000 }).expect(201)
    ).body;
    expect(m).toMatchObject({ opexTotal: 25_000_000, shareBase: 35_000_000, partnerShare: 17_500_000 });
    const ad = m.opex.find((o: { item: string }) => o.item === 'Реклама').id as string;
    const after = (await http(admin, 'delete', month(own, `/opex/${ad}`)).expect(200)).body;
    expect(after).toMatchObject({ opexTotal: 20_000_000, partnerShare: 20_000_000 });
    expect(await prisma.auditLog.count({ where: { entityId: own, action: { in: ['opex.add', 'opex.delete'] } } })).toBe(
      3,
    );

    await http(admin, 'post', month(own, '/opex')).send({ item: '', amount: 1 }).expect(400);
    await http(admin, 'post', month(own, '/opex')).send({ item: 'X', amount: 1.5 }).expect(400);
    await http(admin, 'post', month(own, '/opex')).send({ item: 'X', amount: 0 }).expect(400);
    await http(admin, 'get', `/admin/stations/${own}/months/2026-13`).expect(400);
    await http(admin, 'delete', month(own, `/opex/${crypto.randomUUID()}`)).expect(404);
    await http(admin, 'get', `/admin/stations/${crypto.randomUUID()}/months/${now}`).expect(404);
  });

  it('close: not before the month is over; ZEUS station → 400', async () => {
    expect((await http(admin, 'post', month(own, '/close')).expect(409)).body.code).toBe('month_not_over');
    await expect(app.get(PartnerAccrualsService).close(adminId, zeus, now, after)).rejects.toMatchObject({
      status: 400,
    });
  });

  it('close: share = (600 000 − 200 000) × 50 % posted revenue → partner_payable once; then frozen', async () => {
    const revenueBefore = await ledger.balance(account.revenue);
    const closed = await app.get(PartnerAccrualsService).close(adminId, own, now, after);
    expect(closed).toMatchObject({
      revenue: 60_000_000,
      opexTotal: 20_000_000,
      partnerShare: 20_000_000,
      closed: true,
    });
    expect(await ledger.balance(account.partnerPayable(partnerAId))).toBe(20_000_000n);
    expect(await ledger.balance(account.revenue)).toBe(revenueBefore - 20_000_000n);
    expect(await prisma.auditLog.count({ where: { entityId: own, action: 'month.close' } })).toBe(1);

    await expect(app.get(PartnerAccrualsService).close(adminId, own, now, after)).rejects.toMatchObject({
      status: 409,
    });
    const add = await http(admin, 'post', month(own, '/opex')).send({ item: 'X', amount: 1 }).expect(409);
    expect(add.body.code).toBe('month_closed');
    expect(await ledger.balance(account.partnerPayable(partnerAId))).toBe(20_000_000n);
  });

  it('opex above revenue → share 0, no posting, nothing carried over', async () => {
    await http(admin, 'post', month(empty, '/opex')).send({ item: 'Аренда', amount: 100 }).expect(201);
    const closed = await app.get(PartnerAccrualsService).close(adminId, empty, now, after);
    expect(closed).toMatchObject({ revenue: 0, shareBase: -100, partnerShare: 0, closed: true });
    expect(
      await prisma.ledgerTransaction.count({ where: { idempotencyKey: { startsWith: `partner:${empty}` } } }),
    ).toBe(0);
  });

  it('partner sees only own closed months; another partner nothing; client 403 (rule 3)', async () => {
    const mine = (await http(partnerA, 'get', '/partner/accruals').expect(200)).body as { stationId: string }[];
    expect(mine.map((m) => m.stationId).sort()).toEqual([own, empty].sort());
    expect(mine.find((m) => m.stationId === own)).toMatchObject({
      partnerShare: 20_000_000,
      opex: [{ item: 'Обслуживание', amount: 20_000_000 }],
    });
    expect((await http(partnerB, 'get', '/partner/accruals').expect(200)).body).toEqual([]);
    await http(client, 'get', '/partner/accruals').expect(403);
    await http(partnerA, 'get', month(own)).expect(403);
  });
});
