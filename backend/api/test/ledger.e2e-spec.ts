import { Test, type TestingModule } from '@nestjs/testing';
import fc from 'fast-check';
import { InfraModule, PrismaService } from '../src/infra/infra.module';
import { LedgerModule } from '../src/ledger/ledger.module';
import { InsufficientFundsError, LedgerService } from '../src/ledger/ledger.service';
import { account, capture, hold, release, topup } from '../src/ledger/postings';

describe('LedgerService (e2e, ADR-0007)', () => {
  let ledger: LedgerService;
  let prisma: PrismaService;
  let moduleRef: TestingModule;
  let n = 0;
  const key = () => `test:${Date.now()}:${n++}`;
  const user = () => crypto.randomUUID();

  beforeAll(async () => {
    moduleRef = await Test.createTestingModule({ imports: [InfraModule, LedgerModule] }).compile();
    ledger = moduleRef.get(LedgerService);
    prisma = moduleRef.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
  });

  afterAll(() => moduleRef.close());

  it('same idempotency key twice → one posting, same transaction id', async () => {
    const u = user();
    const k = key();
    const [a, b] = await Promise.all([
      ledger.post({ idempotencyKey: k, kind: 'topup', entries: topup(u, 1000n, 'kaspi') }),
      ledger.post({ idempotencyKey: k, kind: 'topup', entries: topup(u, 1000n, 'kaspi') }),
    ]);
    expect(a.transactionId).toBe(b.transactionId);
    expect([a.created, b.created].sort()).toEqual([false, true]);
    expect(await ledger.balance(account.wallet(u))).toBe(1000n);
  });

  it('hold above the balance → InsufficientFundsError, nothing posted', async () => {
    const u = user();
    await ledger.post({ idempotencyKey: key(), kind: 'topup', entries: topup(u, 500n, 'kaspi') });
    const k = key();
    await expect(ledger.post({ idempotencyKey: k, kind: 'hold', entries: hold(u, 501n) })).rejects.toThrow(
      InsufficientFundsError,
    );
    expect(await prisma.ledgerTransaction.count({ where: { idempotencyKey: k } })).toBe(0);
    expect(await ledger.balance(account.wallet(u))).toBe(500n);
  });

  it('concurrent holds cannot overdraw the wallet', async () => {
    const u = user();
    await ledger.post({ idempotencyKey: key(), kind: 'topup', entries: topup(u, 1000n, 'kaspi') });
    const results = await Promise.allSettled(
      Array.from({ length: 5 }, () => ledger.post({ idempotencyKey: key(), kind: 'hold', entries: hold(u, 300n) })),
    );
    expect(results.filter((r) => r.status === 'fulfilled')).toHaveLength(3);
    expect(await ledger.balance(account.wallet(u))).toBe(100n);
    expect(await ledger.balance(account.hold(u))).toBe(900n);
  });

  it('the database itself refuses UPDATE, DELETE and an unbalanced transaction', async () => {
    await expect(prisma.$executeRawUnsafe('UPDATE ledger_entries SET amount = amount * 2')).rejects.toThrow(
      /append-only/,
    );
    await expect(prisma.$executeRawUnsafe('DELETE FROM ledger_transactions')).rejects.toThrow(/append-only/);
    await expect(
      prisma.$transaction(async (tx) => {
        const t = await tx.ledgerTransaction.create({ data: { idempotencyKey: key(), kind: 'adjustment' } });
        await tx.ledgerEntry.createMany({
          data: [
            { transactionId: t.id, account: 'a', amount: 5n },
            { transactionId: t.id, account: 'b', amount: -4n },
          ],
        });
      }),
    ).rejects.toThrow(/unbalanced/);
  });

  it('property: random top-up / hold / release / capture keep balances >= 0 and the global sum 0', async () => {
    const op = fc.record({
      type: fc.constantFrom('topup', 'hold', 'release', 'capture'),
      amount: fc.bigInt({ min: 1n, max: 5000n }),
      cost: fc.bigInt({ min: 0n, max: 5000n }),
    });
    await fc.assert(
      fc.asyncProperty(fc.array(op, { maxLength: 12 }), async (ops) => {
        const u = user();
        for (const o of ops) {
          const held = await ledger.balance(account.hold(u));
          const entries =
            o.type === 'topup'
              ? topup(u, o.amount, 'acquirer')
              : o.type === 'hold'
                ? hold(u, o.amount)
                : held === 0n
                  ? null
                  : o.type === 'release'
                    ? release(u, held)
                    : capture(u, held, o.cost > held ? held : o.cost);
          if (!entries) continue;
          await ledger.post({ idempotencyKey: key(), kind: o.type, entries }).catch((e: unknown) => {
            if (!(e instanceof InsufficientFundsError)) throw e;
          });
          expect(await ledger.balance(account.wallet(u))).toBeGreaterThanOrEqual(0n);
          expect(await ledger.balance(account.hold(u))).toBeGreaterThanOrEqual(0n);
        }
        const [total] = await prisma.$queryRaw<{ sum: bigint }[]>`
          SELECT COALESCE(SUM(amount), 0)::bigint AS sum FROM ledger_entries`;
        expect(total?.sum).toBe(0n);
      }),
      { numRuns: 15 },
    );
  });
});
