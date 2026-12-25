import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { ENV, type Env } from '../src/config/env';
import { MAX_ATTEMPTS } from '../src/fiscal/providers/fiscal.provider';
import { FiscalService } from '../src/fiscal/fiscal.service';
import { FAKE_FISCAL_FAILS } from '../src/fiscal/providers/fiscal.provider';
import { PrismaService } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { charge, grant } from '../src/ledger/postings';

/** Spec wallet-payments «Фискальный чек»: test provider (FISCAL_PROVIDER=fake in test/global-setup.js). */
describe('fiscal receipts (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let ledger: LedgerService;
  let fiscal: FiscalService;
  let alice: string;
  let aliceId: string;
  let stationId: string;
  let connectorId: string;
  const http = () => request(app.getHttpServer());
  const get = (path: string) => http().get(`/v1${path}`).set('Authorization', `Bearer ${alice}`);

  /** A completed session paid from the wallet, as SessionsService.settle leaves it. */
  const paid = async (cost: bigint) => {
    const s = await prisma.chargingSession.create({
      data: {
        stationId,
        connectorId,
        userId: aliceId,
        idempotencyKey: crypto.randomUUID(),
        idTag: 'T',
        status: 'completed',
        energyWh: 5_000,
        pricePerKwh: 10_000n,
        cost,
        settledAt: new Date(),
        endedAt: new Date(),
      },
    });
    await ledger.post({ idempotencyKey: `grant:${s.id}`, kind: 'adjustment', entries: grant(aliceId, cost) });
    await ledger.post({ idempotencyKey: `session:${s.id}:settle`, kind: 'capture', entries: charge(aliceId, cost) });
    return s.id;
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    ledger = app.get(LedgerService);
    fiscal = app.get(FiscalService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
    aliceId = (await prisma.user.create({ data: { phone: '+77005590001', role: 'client' } })).id;
    alice = await app.get(JwtService).signAsync({ sub: aliceId, role: 'client' });
    const station = await prisma.station.create({
      data: {
        number: 77,
        name: 'F77',
        address: 'пр. Абая, 1',
        lat: 43.2,
        lon: 76.9,
        ocppId: 'FISCAL-77',
        pricePerKwh: 10_000n,
        connectors: { create: [{ ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 }] },
      },
      include: { connectors: true },
    });
    stationId = station.id;
    connectorId = station.connectors[0]!.id;
  });

  afterAll(() => app.close());

  it('a paid session gets a receipt: in the session, in the wallet history, and the page opens', async () => {
    const id = await paid(50_000n);
    expect((await get(`/sessions/${id}`).expect(200)).body.receiptUrl).toBeNull();
    await fiscal.sweep();

    const url = (await get(`/sessions/${id}`).expect(200)).body.receiptUrl as string;
    expect(url).toBe(`${app.get<Env>(ENV).publicApiUrl}/v1/test-receipts/${id}`);
    const { body } = await get('/wallet/transactions').expect(200);
    expect(body.items).toContainEqual(expect.objectContaining({ type: 'charging', sessionId: id, receiptUrl: url }));
    expect(body.items).toContainEqual(expect.objectContaining({ type: 'adjustment', receiptUrl: null }));

    const page = await http().get(`/v1/test-receipts/${id}`).expect(200); // no token: a public page
    expect(page.headers['content-type']).toMatch(/^text\/html/);
    expect(page.text).toContain('ZEUS #77, пр. Абая, 1');
    expect(page.text).toContain('500.00 ₸');
  });

  it('issued once: a second sweep does not touch the session', async () => {
    const id = await paid(20_000n);
    await fiscal.sweep();
    const first = await prisma.chargingSession.findUniqueOrThrow({ where: { id } });
    await fiscal.sweep();
    const again = await prisma.chargingSession.findUniqueOrThrow({ where: { id } });
    expect(again.receiptAttempts).toBe(1);
    expect(again.receiptNumber).toBe(first.receiptNumber);
  });

  it('a failing provider: error kept, retried only after the pause, given up after MAX_ATTEMPTS', async () => {
    const id = await paid(FAKE_FISCAL_FAILS);
    await fiscal.sweep();
    await fiscal.sweep(); // within the pause: not tried again
    let row = await prisma.chargingSession.findUniqueOrThrow({ where: { id } });
    expect(row).toMatchObject({
      receiptAttempts: 1,
      receiptUrl: null,
      receiptError: 'fake fiscal: provider unavailable',
    });

    await prisma.chargingSession.update({
      where: { id },
      data: { receiptAttempts: MAX_ATTEMPTS, receiptTriedAt: null },
    });
    await fiscal.sweep();
    row = await prisma.chargingSession.findUniqueOrThrow({ where: { id } });
    expect(row.receiptAttempts).toBe(MAX_ATTEMPTS);
  });

  it('free and unpaid sessions get no receipt; an unknown or receipt-less page is 404', async () => {
    const free = await prisma.chargingSession.create({
      data: {
        stationId,
        connectorId,
        userId: aliceId,
        idempotencyKey: crypto.randomUUID(),
        idTag: 'T',
        status: 'failed',
        settledAt: new Date(),
      },
    });
    await fiscal.sweep();
    expect((await prisma.chargingSession.findUniqueOrThrow({ where: { id: free.id } })).receiptAttempts).toBe(0);
    await http().get(`/v1/test-receipts/${free.id}`).expect(404);
    await http().get(`/v1/test-receipts/${crypto.randomUUID()}`).expect(404);
  });
});
