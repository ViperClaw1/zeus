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
}

/** Read side of the ledger for one client (ADR-0007: writes only via LedgerService.post). */
@Injectable()
export class WalletRepository {
  constructor(private readonly prisma: PrismaService) {}

  async balances(userId: string): Promise<{ wallet: bigint; hold: bigint }> {
    const [row] = await this.prisma.$queryRaw<{ wallet: bigint; hold: bigint }[]>`
      SELECT COALESCE(SUM(amount) FILTER (WHERE account = ${account.wallet(userId)}), 0)::bigint AS wallet,
             COALESCE(SUM(amount) FILTER (WHERE account = ${account.hold(userId)}), 0)::bigint AS hold
      FROM ledger_entries WHERE account IN (${account.wallet(userId)}, ${account.hold(userId)})`;
    return row ?? { wallet: 0n, hold: 0n };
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
             SUM(e.amount)::bigint AS amount
      FROM ledger_transactions t JOIN ledger_entries e ON e.transaction_id = t.id
      WHERE e.account IN (${accounts[0]}, ${accounts[1]})
        AND (${cursor ?? null}::uuid IS NULL
             OR (t.created_at, t.id) < (SELECT created_at, id FROM ledger_transactions WHERE id = ${cursor ?? null}::uuid))
      GROUP BY t.id
      HAVING SUM(e.amount) <> 0
      ORDER BY t.created_at DESC, t.id DESC
      LIMIT ${PAGE + 1}`;
  }
}
