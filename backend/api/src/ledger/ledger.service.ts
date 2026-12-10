import { Injectable } from '@nestjs/common';
import type { Prisma } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';
import { assertBalanced, nonNegative, type Posting } from './postings';

export class InsufficientFundsError extends Error {
  constructor(readonly account: string) {
    super(`insufficient funds on ${account}`);
  }
}

export interface PostResult {
  transactionId: string;
  /** false: the idempotency key was already used, nothing was posted this time. */
  created: boolean;
}

/**
 * The only writer of ledger_transactions / ledger_entries (ADR-0007).
 * Pass `tx` to post inside the caller's transaction together with its domain
 * change (session status, payment record); without it, post runs in its own.
 */
@Injectable()
export class LedgerService {
  constructor(private readonly prisma: PrismaService) {}

  post(posting: Posting, tx?: Prisma.TransactionClient): Promise<PostResult> {
    assertBalanced(posting.entries);
    return tx ? this.write(tx, posting) : this.prisma.$transaction((t) => this.write(t, posting));
  }

  /** SUM of the account's entries (ponytail: no balance cache yet — indexed SUM is enough at our volume). */
  async balance(account: string, tx?: Prisma.TransactionClient): Promise<bigint> {
    const [row] = await (tx ?? this.prisma).$queryRaw<{ sum: bigint }[]>`
      SELECT COALESCE(SUM(amount), 0)::bigint AS sum FROM ledger_entries WHERE account = ${account}`;
    return row?.sum ?? 0n;
  }

  private async write(tx: Prisma.TransactionClient, p: Posting): Promise<PostResult> {
    // Debited guarded accounts are locked in a fixed order (no deadlocks) until COMMIT,
    // so two concurrent holds cannot both pass the balance check below.
    const guarded = [
      ...new Set(p.entries.filter((e) => e.amount < 0n && nonNegative(e.account)).map((e) => e.account)),
    ];
    for (const acc of guarded.sort()) {
      await tx.$queryRaw`SELECT 1 FROM pg_advisory_xact_lock(hashtextextended(${acc}, 0))`; // void → not deserializable
    }
    // A concurrent post with the same key waits on the unique index, then gets no row.
    const [inserted] = await tx.$queryRaw<{ id: string }[]>`
      INSERT INTO ledger_transactions (id, idempotency_key, kind)
      VALUES (gen_random_uuid(), ${p.idempotencyKey}, ${p.kind}::"LedgerKind")
      ON CONFLICT (idempotency_key) DO NOTHING
      RETURNING id`;
    if (!inserted) {
      const existing = await tx.ledgerTransaction.findUniqueOrThrow({ where: { idempotencyKey: p.idempotencyKey } });
      return { transactionId: existing.id, created: false };
    }
    await tx.ledgerEntry.createMany({ data: p.entries.map((e) => ({ transactionId: inserted.id, ...e })) });
    for (const acc of guarded) {
      if ((await this.balance(acc, tx)) < 0n) throw new InsufficientFundsError(acc);
    }
    return { transactionId: inserted.id, created: true };
  }
}
