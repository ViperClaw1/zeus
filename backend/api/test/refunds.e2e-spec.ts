import { randomUUID } from 'node:crypto';
import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import { strFromU8, unzipSync } from 'fflate';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { account, charge, grant } from '../src/ledger/postings';

/** Spec wallet-payments «Ручной возврат»: to the wallet, at most the cost, once per key, audited. */
describe('admin refunds (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let ledger: LedgerService;
  let admin: string;
  let accountant: string;
  let client: string;
  let partner: string;
  let clientId: string;
  let paid: string; // settled for 3 000 tiyn
  let running: string;

  const refund = (token: string, body: object, key: string | null = randomUUID()) => {
    const r = request(app.getHttpServer()).post('/v1/admin/refunds').set('Authorization', `Bearer ${token}`);
    return (key ? r.set('Idempotency-Key', key) : r).send(body);
  };
  const get = (token: string, path: string) =>
    request(app.getHttpServer()).get(`/v1${path}`).set('Authorization', `Bearer ${token}`);
  const wallet = () => ledger.balance(account.wallet(clientId));

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    ledger = app.get(LedgerService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
    const [boss, books, owner, user] = await Promise.all(
      (['admin', 'accountant', 'partner', 'client'] as const).map((role, i) =>
        prisma.user.create({ data: { phone: `+7700559100${i}`, role } }),
      ),
    );
    clientId = user!.id;
    const station = await prisma.station.create({
      data: {
        number: 7,
        name: 'S7',
        lat: 43.2,
        lon: 76.9,
        ocppId: 'RF-7',
        pricePerKwh: 10_000n,
        partnerId: owner!.id,
        connectors: {
          create: [
            { ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 },
            { ocppConnectorId: 2, type: 'CCS2', currentType: 'DC', powerKw: 60 },
          ],
        },
      },
      include: { connectors: { orderBy: { ocppConnectorId: 'asc' } } },
    });
    await ledger.post({ idempotencyKey: 'grant:client', kind: 'adjustment', entries: grant(clientId, 10_000n) });
    const session = (n: number, data: object) =>
      prisma.chargingSession.create({
        data: {
          stationId: station.id,
          connectorId: station.connectors[n]!.id,
          userId: clientId,
          idempotencyKey: `k${n}`,
          idTag: `T${n}`,
          ...data,
        },
      });
    paid = (
      await session(0, {
        status: 'completed',
        cost: 3_000n,
        energyWh: 3_000,
        endedAt: new Date(),
        settledAt: new Date(),
      })
    ).id;
    await ledger.post({ idempotencyKey: `session:${paid}:settle`, kind: 'capture', entries: charge(clientId, 3_000n) });
    running = (
      await session(1, { status: 'charging', activeConnectorId: station.connectors[1]!.id, cost: 500n, energyWh: 500 })
    ).id;
    const jwt = app.get(JwtService);
    admin = await jwt.signAsync({ sub: boss!.id, role: 'admin' });
    accountant = await jwt.signAsync({ sub: books!.id, role: 'accountant' });
    client = await jwt.signAsync({ sub: clientId, role: 'client' });
    partner = await jwt.signAsync({ sub: owner!.id, role: 'partner' });
  });

  afterAll(() => app.close());

  it('refunds to the wallet: revenue → user_wallet, audited on the client; a retry is the same refund', async () => {
    const key = randomUUID();
    const body = { sessionId: paid, amount: 1_000, reason: ' Станция недодала энергию ' };
    const first = (await refund(admin, body, key).expect(201)).body;
    expect(first).toMatchObject({ sessionId: paid, amount: 1_000, refunded: 1_000 });
    expect(await wallet()).toBe(8_000n); // 10 000 − 3 000 + 1 000
    expect((await refund(admin, body, key).expect(201)).body).toEqual(first);
    expect(await wallet()).toBe(8_000n);
    expect(await prisma.ledgerTransaction.count({ where: { kind: 'refund' } })).toBe(1);
    const audit = await prisma.auditLog.findFirstOrThrow({ where: { action: 'refund.create' } });
    expect(audit.entityId).toBe(clientId);
    expect(audit.after).toMatchObject({
      sessionId: paid,
      amount: 1_000,
      refunded: 1_000,
      reason: 'Станция недодала энергию',
    });
    await refund(admin, { ...body, amount: 999 }, key).expect(409, /idempotency_conflict/);
  });

  it('never more than the cost, also concurrently', async () => {
    await refund(admin, { sessionId: paid, amount: 2_001, reason: 'r' }).expect(409, /refund_exceeds_cost/);
    const both = await Promise.all([
      refund(admin, { sessionId: paid, amount: 1_500, reason: 'r' }),
      refund(admin, { sessionId: paid, amount: 1_500, reason: 'r' }),
    ]);
    // 2 000 left: the session row lock lets exactly one through.
    expect(both.map((r) => r.status).sort()).toEqual([201, 409]);
    await refund(admin, { sessionId: paid, amount: 500, reason: 'r' }).expect(201, /"refunded":3000/);
    await refund(admin, { sessionId: paid, amount: 1, reason: 'r' }).expect(409, /refund_exceeds_cost/);
    expect(await wallet()).toBe(10_000n);
  });

  it('the history, the card, the client wallet and the partner home see it', async () => {
    const history = (await get(admin, `/admin/users/${clientId}/sessions`).expect(200)).body.items;
    expect(history.find((s: { id: string }) => s.id === paid)).toMatchObject({ cost: 3_000, refunded: 3_000 });
    expect(history.find((s: { id: string }) => s.id === running)).toMatchObject({ refunded: 0 });
    expect((await get(admin, `/admin/users/${clientId}`).expect(200)).body.spent).toBe(0);
    const tx = (await get(client, '/wallet/transactions').expect(200)).body.items;
    expect(tx.filter((t: { type: string }) => t.type === 'refund').map((t: { amount: number }) => t.amount)).toEqual([
      500, 1_500, 1_000,
    ]);
    // Refunds come off the station's revenue; the session still counts once.
    expect((await get(partner, '/partner/dashboard').expect(200)).body).toMatchObject({
      revenue: 0,
      sessions: 1,
      energyWh: 3_000,
    });
  });

  it('the report: a refund is its own row with a minus, not a session', async () => {
    const day = new Date(Date.now() + 5 * 3600_000).toISOString().slice(0, 10); // Almaty
    const binary = (res: request.Response, cb: (e: Error | null, body: Buffer) => void) => {
      const chunks: Buffer[] = [];
      const raw = res as unknown as NodeJS.ReadableStream; // supertest hands the raw response here
      raw.on('data', (c: Buffer) => chunks.push(c));
      raw.on('end', () => cb(null, Buffer.concat(chunks)));
    };
    const res = await get(admin, `/admin/reports.xlsx?from=${day}&to=${day}`).buffer(true).parse(binary).expect(200);
    const sessions = strFromU8(unzipSync(new Uint8Array(res.body as Buffer))['xl/worksheets/sheet1.xml']!);
    expect(sessions.match(/ZEUS #7 · возврат/g)).toHaveLength(3);
    expect(sessions).toContain('<v>-15.00</v>');
    expect(sessions).toContain('Итого: 1');
  });

  it('only a paid session of a live account; 404, 400 on bad input', async () => {
    await refund(admin, { sessionId: running, amount: 100, reason: 'r' }).expect(409, /session_not_refundable/);
    await refund(admin, { sessionId: randomUUID(), amount: 100, reason: 'r' }).expect(404);
    await refund(admin, { sessionId: paid, amount: 100, reason: 'r' }, null).expect(400);
    await refund(admin, { sessionId: paid, amount: 100, reason: 'r' }, 'not-a-uuid').expect(400);
    await refund(admin, { sessionId: paid, amount: 100, reason: '   ' }).expect(400);
    await refund(admin, { sessionId: paid, amount: 0, reason: 'r' }).expect(400);
  });

  it('admins only: the accountant, the partner and the client get 403', async () => {
    for (const token of [accountant, partner, client]) {
      await refund(token, { sessionId: paid, amount: 100, reason: 'r' }).expect(403);
    }
  });
});
