import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { strFromU8, unzipSync } from 'fflate';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { capture, grant, hold } from '../src/ledger/postings';

/** Spec partner-mode: the Excel report holds the sessions, closed months and opex of own stations only. */
describe('partner report (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let ledger: LedgerService;
  let partnerA: string;
  let partnerB: string;
  let client: string;
  let admin: string;
  let accountant: string;
  let a2: string;
  let b1: string;

  // Almaty today, the previous month and the one before it.
  const today = new Date(Date.now() + 5 * 3600_000);
  const day = today.toISOString().slice(0, 10);
  const monthAgo = (n: number) =>
    new Date(Date.UTC(today.getUTCFullYear(), today.getUTCMonth() - n, 1)).toISOString().slice(0, 7);
  const from = `${monthAgo(1)}-01`;

  const binary = (res: request.Response, cb: (e: Error | null, body: Buffer) => void) => {
    const chunks: Buffer[] = [];
    // supertest hands the raw Node response here despite the Response type.
    const raw = res as unknown as NodeJS.ReadableStream;
    raw.on('data', (c: Buffer) => chunks.push(c));
    raw.on('end', () => cb(null, Buffer.concat(chunks)));
  };
  const get = (token: string, query: string, scope: 'partner' | 'admin' = 'partner') =>
    request(app.getHttpServer()).get(`/v1/${scope}/reports.xlsx${query}`).set('Authorization', `Bearer ${token}`);
  /** Sheet XML by number: 1 sessions, 2 accruals, 3 opex. */
  const sheets = async (token: string, query: string, scope: 'partner' | 'admin' = 'partner') => {
    const res = await get(token, query, scope).buffer(true).parse(binary).expect(200);
    expect(res.headers['content-type']).toContain('spreadsheetml.sheet');
    const book = unzipSync(new Uint8Array(res.body as Buffer));
    return [1, 2, 3].map((i) => strFromU8(book[`xl/worksheets/sheet${i}.xml`]!));
  };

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
    const user = (phone: string, role: 'partner' | 'client') => prisma.user.create({ data: { phone, role } });
    const [a, b, driver] = await Promise.all([
      user('+77005580001', 'partner'),
      user('+77005580002', 'partner'),
      user('+77005580003', 'client'),
    ]);
    const station = async (number: number, partnerId: string) =>
      (
        await prisma.station.create({
          data: {
            number,
            name: `R${number}`,
            lat: 43.2,
            lon: 76.9,
            ocppId: `RPT-${number}`,
            pricePerKwh: 10_000n,
            partnerId,
            partnerRateBp: 5000,
            connectors: { create: [{ ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 }] },
          },
        })
      ).id;
    let a1: string;
    [a1, a2, b1] = await Promise.all([station(41, a.id), station(42, a.id), station(43, b.id)]);
    await charged(a1, driver.id, 123_456n, 1_500);
    await charged(a2, driver.id, 50_000n, 700);
    await charged(b1, driver.id, 9_999_900n, 99_000);
    // Closed months of A: the previous one is in the period, the one before is not.
    for (const [month, share] of [
      [monthAgo(1), 7_000_000n],
      [monthAgo(2), 1n],
    ] as const) {
      await prisma.partnerAccrual.create({
        data: {
          stationId: a1,
          month: new Date(`${month}-01`),
          partnerId: a.id,
          revenue: 20_000_000n,
          opex: 6_000_000n,
          rateBp: 5000,
          share,
          closedBy: a.id,
        },
      });
      await prisma.stationOpex.create({
        data: {
          stationId: a1,
          month: new Date(`${month}-01`),
          item: `Аренда ${month}`,
          amount: 6_000_000n,
          createdBy: a.id,
        },
      });
    }
    const jwt = app.get(JwtService);
    partnerA = await jwt.signAsync({ sub: a.id, role: 'partner' });
    partnerB = await jwt.signAsync({ sub: b.id, role: 'partner' });
    client = await jwt.signAsync({ sub: driver.id, role: 'client' });
    admin = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'admin' });
    accountant = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'accountant' });
  });

  afterAll(() => app.close());

  it('own sessions with totals, closed months in the period, their opex', async () => {
    const [sessions, accruals, opex] = await sheets(partnerA, `?from=${from}&to=${day}`);
    expect(sessions).toContain('ZEUS #41');
    expect(sessions).toContain('<v>1234.56</v>');
    expect(sessions).toContain('Итого: 2');
    expect(sessions).toContain('<v>2.200</v>'); // 1.5 + 0.7 kWh
    expect(sessions).toContain('<v>1734.56</v>'); // 1234.56 + 500.00 ₸
    expect(sessions).not.toContain('ZEUS #43');
    expect(accruals).toContain(monthAgo(1));
    expect(accruals).not.toContain(monthAgo(2));
    expect(accruals).toContain('<v>70000.00</v>');
    expect(accruals).toContain('<v>50.00</v>'); // rate, %
    expect(opex).toContain(`Аренда ${monthAgo(1)}`);
    expect(opex).not.toContain(`Аренда ${monthAgo(2)}`);
  });

  it('one station: only its sessions and months', async () => {
    const [sessions, accruals] = await sheets(partnerA, `?from=${day}&to=${day}&stationId=${a2}`);
    expect(sessions).toContain('ZEUS #42');
    expect(sessions).not.toContain('ZEUS #41');
    expect(accruals).not.toContain(monthAgo(1));
  });

  it('bad periods → 400', async () => {
    for (const q of [
      '',
      `?from=${day}`,
      `?from=${day}&to=${from}`,
      '?from=2026-02-30&to=2026-03-01',
      '?from=2025-01-01&to=2026-01-02',
    ]) {
      await get(partnerA, q).expect(400);
    }
    await get(partnerA, `?from=${day}&to=${day}&stationId=nope`).expect(400);
  });

  it('foreign station → 404; another partner sees only theirs; client 403 (rule 3)', async () => {
    await get(partnerA, `?from=${day}&to=${day}&stationId=${b1}`).expect(404);
    const [sessions, accruals] = await sheets(partnerB, `?from=${from}&to=${day}`);
    expect(sessions).toContain('ZEUS #43');
    expect(sessions).not.toContain('ZEUS #41');
    expect(accruals).not.toContain('ZEUS #');
    await get(client, `?from=${day}&to=${day}`).expect(403);
  });

  it('admin: every station and partner; one station; accountant too; partner and client 403', async () => {
    const [sessions, accruals, opex] = await sheets(admin, `?from=${from}&to=${day}`, 'admin');
    for (const n of [41, 42, 43]) expect(sessions).toContain(`ZEUS #${n}`);
    expect(sessions).toContain('Итого: 3');
    expect(accruals).toContain(monthAgo(1));
    expect(opex).toContain(`Аренда ${monthAgo(1)}`);
    const [one] = await sheets(accountant, `?from=${day}&to=${day}&stationId=${b1}`, 'admin');
    expect(one).toContain('ZEUS #43');
    expect(one).not.toContain('ZEUS #41');
    await get(admin, `?from=${day}&to=${day}&stationId=${crypto.randomUUID()}`, 'admin').expect(404);
    await get(admin, `?from=${day}`, 'admin').expect(400);
    await get(partnerA, `?from=${day}&to=${day}`, 'admin').expect(403);
    await get(client, `?from=${day}&to=${day}`, 'admin').expect(403);
  });
});
