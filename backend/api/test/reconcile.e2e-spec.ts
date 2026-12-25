import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';
import { account } from '../src/ledger/postings';
import { LedgerService } from '../src/ledger/ledger.service';
import { FakeAcquirer } from '../src/payments/providers/acquirer.provider';
import { ReconcileService } from '../src/payments/reconcile.service';

/** Spec wallet-payments «Сверка»: stuck topups settled once, the rest reported. */
describe('payments reconciliation (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let service: ReconcileService;
  let userId: string;
  const minutesAgo = (m: number) => new Date(Date.now() - m * 60_000);
  const pending = (amount: bigint, createdAt: Date, uid: string | null = userId) =>
    prisma.topup.create({
      data: { userId: uid, idempotencyKey: crypto.randomUUID(), amount, provider: 'fake', createdAt },
    });
  const refs = async () => (await service.report(new Date(0), new Date())).map((m) => `${m.kind}:${m.ref}`);

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await moduleRef.get<Redis>(REDIS).flushdb();
    await app.init();
    prisma = app.get(PrismaService);
    service = app.get(ReconcileService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
    userId = (await prisma.user.create({ data: { phone: '+77005590001', role: 'client' } })).id;
  });

  afterAll(() => app.close());

  it('a topup pending > 15 min gets the acquirer outcome and one posting; a fresh one waits', async () => {
    const stale = await pending(200_000n, minutesAgo(20));
    const declined = await pending(FakeAcquirer.DECLINED_AMOUNT, minutesAgo(20));
    const fresh = await pending(300_000n, minutesAgo(1));
    expect(await refs()).toEqual(expect.arrayContaining([`topup_pending:${stale.id}`, `topup_pending:${declined.id}`]));

    expect(await service.settlePending()).toBe(2);
    expect(await service.settlePending()).toBe(0);

    const rows = await prisma.topup.findMany({ where: { id: { in: [stale.id, declined.id, fresh.id] } } });
    const status = Object.fromEntries(rows.map((r) => [r.id, r.status]));
    expect(status).toEqual({ [stale.id]: 'succeeded', [declined.id]: 'failed', [fresh.id]: 'pending' });
    expect(await prisma.ledgerTransaction.count({ where: { idempotencyKey: `acq:${stale.id}` } })).toBe(1);
    expect(await app.get(LedgerService).balance(account.wallet(userId))).toBe(200_000n);
    expect(await refs()).not.toContain(`topup_pending:${fresh.id}`);
    expect(await refs()).not.toContain(`topup_pending:${stale.id}`);
  });

  it('reports a succeeded topup or a Kaspi payment without its posting, and a deleted user’s stuck topup', async () => {
    const unposted = await prisma.topup.create({
      data: { userId, idempotencyKey: crypto.randomUUID(), amount: 50_000n, provider: 'fake', status: 'succeeded' },
    });
    await prisma.kaspiPayment.create({
      data: { txnId: '990001', userId, account: '77005590001', amount: 70_000n, txnDate: '20261225120000' },
    });
    const orphan = await pending(80_000n, minutesAgo(30), null);

    await service.settlePending();

    expect((await prisma.topup.findUniqueOrThrow({ where: { id: orphan.id } })).status).toBe('pending');
    expect(await refs()).toEqual(
      expect.arrayContaining([`topup_unposted:${unposted.id}`, 'kaspi_unposted:990001', `topup_pending:${orphan.id}`]),
    );
    const counts = await service.counts();
    expect(counts).toMatchObject({ unbalanced: 0, topup_unposted: 1, kaspi_unposted: 1, topup_pending: 1 });
  });

  it('a day outside the mismatches reports nothing', async () => {
    expect(await service.report(new Date('2020-01-01T00:00:00+05:00'), new Date('2020-01-02T00:00:00+05:00'))).toEqual(
      [],
    );
  });
});
