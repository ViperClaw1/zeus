import { Injectable } from '@nestjs/common';
import type { KaspiPayment } from '@prisma/client';
import { tenge } from '../common/xlsx';
import { LedgerService } from '../ledger/ledger.service';
import { topup } from '../ledger/postings';
import { RealtimeService } from '../realtime/realtime.service';
import { TOPUP_MAX, TOPUP_MIN } from './dto/topup-input.dto';
import { KaspiRepository } from './kaspi.repository';

/** Kaspi provider protocol result codes (spec wallet-payments «Kaspi»). */
export const KASPI_RESULT = { ok: 0, notFound: 1, error: 5 } as const;

/** One answer to Kaspi; the controller renders it as XML. */
export interface KaspiAnswer {
  txnId: string;
  result: (typeof KASPI_RESULT)[keyof typeof KASPI_RESULT];
  /** `pay` only: our payment number. */
  prvTxn?: string;
  /** `pay` only: tenge with two decimals, «500.00». */
  sum?: string;
  comment: string;
}

/** Ledger key of a Kaspi top-up (ADR-0007): the history shows it as `method: kaspi`. */
export const kaspiKey = (txnId: string): string => `kaspi:${txnId}`;

const TXN_ID = /^\d{1,18}$/;
/** The account regex we give Kaspi: the client's phone without +, KZ or KG (spec auth). */
const ACCOUNT = /^(7\d{10}|996\d{9})$/;
const SUM = /^(\d{1,9})(?:\.(\d{1,2}))?$/;
const TXN_DATE = /^\d{14}$/;

type Query = Record<string, unknown>;

/**
 * Spec wallet-payments: Kaspi calls `check` (does the account exist) and `pay`
 * (credit it). Only the database inside the request — Kaspi drops it after 15 s.
 * Unexpected errors are a 500, not a result code: Kaspi treats it as no answer.
 */
@Injectable()
export class KaspiService {
  constructor(
    private readonly repo: KaspiRepository,
    private readonly ledger: LedgerService,
    private readonly realtime: RealtimeService,
  ) {}

  async handle(q: Query): Promise<KaspiAnswer> {
    const txnId = str(q['txn_id']);
    if (!TXN_ID.test(txnId)) return error('', 'bad txn_id');
    const account = str(q['account']);
    switch (q['command']) {
      case 'check':
        // `sum` in check is a placeholder from the terminal: the protocol says to ignore it.
        return (await this.client(account)) ? { txnId, result: KASPI_RESULT.ok, comment: '' } : notFound(txnId);
      case 'pay':
        return this.pay(txnId, account, str(q['sum']), str(q['txn_date']));
      default:
        return error(txnId, 'bad command');
    }
  }

  /** A repeated `txn_id` answers what the first `pay` did, whatever else it carries (protocol §7). */
  private async pay(txnId: string, account: string, sum: string, txnDate: string): Promise<KaspiAnswer> {
    const done = await this.repo.findByTxn(txnId);
    if (done) return paid(done);
    const amount = tiyn(sum);
    if (amount === null || !TXN_DATE.test(txnDate)) return error(txnId, 'bad sum or txn_date');
    if (amount < TOPUP_MIN || amount > TOPUP_MAX) return error(txnId, 'sum out of range');
    const userId = await this.client(account);
    if (!userId) return notFound(txnId);
    const posting = {
      idempotencyKey: kaspiKey(txnId),
      kind: 'topup' as const,
      entries: topup(userId, amount, 'kaspi'),
    };
    const row =
      (await this.repo.create({ txnId, userId, account, amount, txnDate }, (tx) => this.ledger.post(posting, tx))) ??
      (await this.repo.findByTxn(txnId)); // a concurrent pay with this txn_id won
    if (!row) throw new Error(`kaspi payment ${txnId} vanished after a unique conflict`);
    this.realtime.walletChanged(userId);
    return paid(row);
  }

  private client(account: string): Promise<string | null> {
    return ACCOUNT.test(account) ? this.repo.findClient(`+${account}`) : Promise.resolve(null);
  }
}

/** «500.00» → 50 000 tiyn, no floats (ADR-0007); null if it is not a sum. */
export function tiyn(sum: string): bigint | null {
  const m = SUM.exec(sum);
  if (!m) return null;
  return BigInt(m[1]!) * 100n + BigInt((m[2] ?? '0').padEnd(2, '0'));
}

const str = (v: unknown): string => (typeof v === 'string' ? v : '');
const paid = (r: KaspiPayment): KaspiAnswer => ({
  txnId: r.txnId,
  result: KASPI_RESULT.ok,
  prvTxn: String(r.id),
  sum: tenge(r.amount),
  comment: 'OK',
});
const notFound = (txnId: string): KaspiAnswer => ({
  txnId,
  result: KASPI_RESULT.notFound,
  comment: 'account not found',
});
const error = (txnId: string, comment: string): KaspiAnswer => ({ txnId, result: KASPI_RESULT.error, comment });
