import { Injectable } from '@nestjs/common';
import type { LedgerKind } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';
import { account } from '../ledger/postings';

export const PAGE = 20;

export interface HistoryRow {
  id: string;
  kind: LedgerKind;
  idempotencyKey: string;
  createdAt: Date;
  /** Net change of the client's money (wallet + hold) in this ledger transaction. */
  amount: bigint;
  /** Fiscal receipt of the session a `session:<id>:settle` transaction paid; null otherwise. */
  receiptUrl: string | null;
}

/** Read side of the ledger for one client (ADR-0007: writes only via LedgerService.post). */
@Injectable()
export class WalletRepository {
  constructor(private readonly prisma: PrismaService) {}

  async balance(userId: string): Promise<bigint> {
    const [row] = await this.prisma.$queryRaw<{ wallet: bigint }[]>`
      SELECT COALESCE(SUM(amount), 0)::bigint AS wallet
      FROM ledger_entries WHERE account = ${account.wallet(userId)}`;
    return row?.wallet ?? 0n;
  }

  /**
   * Transactions that changed wallet + hold, newest first, PAGE + 1 rows. A hold and
   * its release net to 0 and drop out; a settled session is its capture alone.
   * Cursor = id of the last row of the previous page (keyset on created_at, id).
   */
  history(userId: string, cursor?: string): Promise<HistoryRow[]> {
    const accounts = [account.wallet(userId), account.hold(userId)];
    return this.prisma.$queryRaw<HistoryRow[]>`
      SELECT t.id, t.kind, t.idempotency_key AS "idempotencyKey", t.created_at AS "createdAt",
             SUM(e.amount)::bigint AS amount, s.receipt_url AS "receiptUrl"
      FROM ledger_transactions t JOIN ledger_entries e ON e.transaction_id = t.id
      LEFT JOIN charging_sessions s
        ON s.id = substring(t.idempotency_key from '^session:([0-9a-f-]{36}):settle$')::uuid
      WHERE e.account IN (${accounts[0]}, ${accounts[1]})
        AND (${cursor ?? null}::uuid IS NULL
             OR (t.created_at, t.id) < (SELECT created_at, id FROM ledger_transactions WHERE id = ${cursor ?? null}::uuid))
      GROUP BY t.id, s.receipt_url
      HAVING SUM(e.amount) <> 0
      ORDER BY t.created_at DESC, t.id DESC
      LIMIT ${PAGE + 1}`;
  }
}
