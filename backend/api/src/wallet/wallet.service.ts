import { HttpStatus, Injectable } from '@nestjs/common';
import { isUUID } from 'class-validator';
import { ProblemException } from '../common/problem';
import { type HistoryRow, PAGE, WalletRepository } from './wallet.repository';

/** OpenAPI `Wallet`. */
export interface Wallet {
  balance: number;
}

/** OpenAPI `WalletTransaction`. */
export interface WalletTransaction {
  id: string;
  type: 'topup' | 'charging' | 'refund' | 'adjustment';
  amount: number;
  createdAt: string;
  sessionId: string | null;
  method: 'kaspi' | 'card' | null;
  receiptUrl: string | null;
}

/** Spec wallet-payments: balance and history straight from the ledger, no cached balance. */
@Injectable()
export class WalletService {
  constructor(private readonly repo: WalletRepository) {}

  async wallet(userId: string): Promise<Wallet> {
    return { balance: Number(await this.repo.balance(userId)) };
  }

  async history(userId: string, cursor?: string): Promise<{ items: WalletTransaction[]; nextCursor: string | null }> {
    if (cursor !== undefined && !isUUID(cursor))
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const rows = await this.repo.history(userId, cursor);
    const items = rows.slice(0, PAGE).map(toApi);
    return { items, nextCursor: rows.length > PAGE ? (items.at(-1)?.id ?? null) : null };
  }
}

/** Idempotency keys (ADR-0007, skill ledger-operation): `session:<id>:settle`, `kaspi:<txn>`, `acq:<payment>`. */
export function toApi(r: HistoryRow): WalletTransaction {
  const session = /^session:([0-9a-f-]{36}):/.exec(r.idempotencyKey);
  const type = r.kind === 'topup' || r.kind === 'refund' ? r.kind : r.kind === 'capture' ? 'charging' : 'adjustment'; // manual grants and corrections; a hold/release never nets ≠ 0
  return {
    id: r.id,
    type,
    amount: Number(r.amount),
    createdAt: r.createdAt.toISOString(),
    sessionId: type === 'charging' ? (session?.[1] ?? null) : null,
    method: type !== 'topup' ? null : r.idempotencyKey.startsWith('kaspi:') ? 'kaspi' : 'card',
    receiptUrl: type === 'charging' ? r.receiptUrl : null,
  };
}
