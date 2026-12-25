import { Injectable } from '@nestjs/common';
import type { Topup } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

/** What the reconciliation finds (spec wallet-payments «Сверка»). */
export type MismatchKind = 'unbalanced' | 'topup_pending' | 'topup_unposted' | 'kaspi_unposted';
export const MISMATCH_KINDS: MismatchKind[] = ['unbalanced', 'topup_pending', 'topup_unposted', 'kaspi_unposted'];

export interface Mismatch {
  kind: MismatchKind;
  /** Ledger key, topup id or Kaspi txn_id. */
  ref: string;
  /** Tiyn: the transaction's non-zero sum, or the payment amount. */
  amount: bigint;
  at: Date;
}

/** Read-only queries of the reconciliation; money moves only through TopupsService.settle. */
@Injectable()
export class ReconcileRepository {
  constructor(private readonly prisma: PrismaService) {}

  stalePending(before: Date, limit: number): Promise<Topup[]> {
    return this.prisma.topup.findMany({
      where: { status: 'pending', createdAt: { lt: before } },
      orderBy: { createdAt: 'asc' },
      take: limit,
    });
  }

  /**
   * Every mismatch created in [from, to). A pending topup counts once older than `staleBefore`.
   * Keys as topupKey / kaspiKey build them (`acq:`, `kaspi:`).
   * ponytail: anti-joins over all topups and Kaspi payments per call; a created_at index when they reach 10⁵ rows.
   */
  mismatches(from: Date, to: Date, staleBefore: Date): Promise<Mismatch[]> {
    return this.prisma.$queryRaw<Mismatch[]>`
      SELECT 'unbalanced' AS kind, t.idempotency_key AS ref, SUM(e.amount)::bigint AS amount, t.created_at AS at
        FROM ledger_transactions t JOIN ledger_entries e ON e.transaction_id = t.id
       WHERE t.created_at >= ${from} AND t.created_at < ${to}
       GROUP BY t.id HAVING SUM(e.amount) <> 0
      UNION ALL
      SELECT 'topup_pending', p.id::text, p.amount, p.created_at FROM topups p
       WHERE p.status = 'pending' AND p.created_at < ${staleBefore} AND p.created_at >= ${from} AND p.created_at < ${to}
      UNION ALL
      SELECT 'topup_unposted', p.id::text, p.amount, p.created_at FROM topups p
       WHERE p.status = 'succeeded' AND p.created_at >= ${from} AND p.created_at < ${to}
         AND NOT EXISTS (SELECT 1 FROM ledger_transactions t WHERE t.idempotency_key = 'acq:' || p.id)
      UNION ALL
      SELECT 'kaspi_unposted', k.txn_id, k.amount, k.created_at FROM kaspi_payments k
       WHERE k.created_at >= ${from} AND k.created_at < ${to}
         AND NOT EXISTS (SELECT 1 FROM ledger_transactions t WHERE t.idempotency_key = 'kaspi:' || k.txn_id)
      ORDER BY at`;
  }
}
