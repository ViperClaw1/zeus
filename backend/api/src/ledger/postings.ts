import type { LedgerKind } from '@prisma/client';

/** Accounts (ADR-0007). Positive balance = money the account holds; clearing accounts go negative. */
export const account = {
  wallet: (userId: string) => `user_wallet:${userId}`,
  hold: (userId: string) => `user_hold:${userId}`,
  kaspi: 'kaspi_clearing',
  acquirer: 'acquirer_clearing',
  revenue: 'revenue',
  /** What ZEUS owes the partner; paid out manually (spec partner-mode). */
  partnerPayable: (partnerId: string) => `partner_payable:${partnerId}`,
  /** Money accounting transferred to partners; matched against the bank statement. */
  partnerPayouts: 'partner_payouts',
  /** Manual credits (dev/staging grants, corrections); audited by who ran them. */
  adjustment: 'manual_adjustment',
} as const;

/** These may never go below 0: a posting that would do it is refused (InsufficientFundsError). */
export const nonNegative = (acc: string): boolean =>
  acc.startsWith('user_wallet:') || acc.startsWith('user_hold:') || acc.startsWith('partner_payable:');

export interface Entry {
  account: string;
  amount: bigint;
}

export interface Posting {
  /** Provider or business key: `kaspi:<txn_id>`, `session:<id>:settle`. A repeat posts nothing. */
  idempotencyKey: string;
  kind: LedgerKind;
  entries: Entry[];
}

export class UnbalancedPostingError extends Error {}

/** ≥ 2 non-zero entries summing to 0 (the database re-checks at COMMIT). */
export function assertBalanced(entries: Entry[]): void {
  if (entries.length < 2) throw new UnbalancedPostingError('a posting needs at least 2 entries');
  if (entries.some((e) => e.amount === 0n)) throw new UnbalancedPostingError('zero entry');
  const sum = entries.reduce((s, e) => s + e.amount, 0n);
  if (sum !== 0n) throw new UnbalancedPostingError(`entries sum to ${sum}, not 0`);
}

function positive(amount: bigint): bigint {
  if (amount <= 0n) throw new UnbalancedPostingError(`amount must be > 0, got ${amount}`);
  return amount;
}

/** Top-up confirmed by Kaspi or the acquirer: clearing → wallet. */
export const topup = (userId: string, amount: bigint, source: 'kaspi' | 'acquirer'): Entry[] => [
  { account: account[source], amount: -positive(amount) },
  { account: account.wallet(userId), amount },
];

/** Manual credit to a wallet (dev/staging test money): adjustment → wallet. */
export const grant = (userId: string, amount: bigint): Entry[] => [
  { account: account.adjustment, amount: -positive(amount) },
  { account: account.wallet(userId), amount },
];

/** Session over: its cost goes from the wallet to revenue. The partner share is posted per month (spec partner-mode). */
export const charge = (userId: string, cost: bigint): Entry[] => [
  { account: account.wallet(userId), amount: -positive(cost) },
  { account: account.revenue, amount: cost },
];

/** Sessions before 2026-12-19 only (with `release`, `capture`): the limit moved from the wallet to a hold. */
export const hold = (userId: string, amount: bigint): Entry[] => [
  { account: account.wallet(userId), amount: -positive(amount) },
  { account: account.hold(userId), amount },
];

/** Session failed before charging: the hold goes back whole. */
export const release = (userId: string, amount: bigint): Entry[] => hold(userId, amount).map(negate);

/**
 * Session completed: the hold is closed, `cost` goes to revenue, the rest back
 * to the wallet.
 */
export function capture(userId: string, held: bigint, cost: bigint): Entry[] {
  positive(held);
  if (cost < 0n || cost > held) throw new UnbalancedPostingError(`cost ${cost} outside 0..${held}`);
  return [
    { account: account.hold(userId), amount: -held },
    { account: account.revenue, amount: cost },
    { account: account.wallet(userId), amount: held - cost },
  ].filter((e) => e.amount !== 0n);
}

/**
 * Manual refund of a session (spec wallet-payments): back from revenue to the
 * wallet. Revenue shrinks in the refund's month, the partner's base with it.
 */
export const refund = (userId: string, amount: bigint): Entry[] => [
  { account: account.revenue, amount: -positive(amount) },
  { account: account.wallet(userId), amount },
];

/** Month close: the partner's share of the station's revenue becomes owed to the partner. */
export const partnerShare = (partnerId: string, amount: bigint): Entry[] => [
  { account: account.revenue, amount: -positive(amount) },
  { account: account.partnerPayable(partnerId), amount },
];

/** Accounting paid the partner: the debt shrinks by the transfer (never below 0, see nonNegative). */
export const partnerPayout = (partnerId: string, amount: bigint): Entry[] => [
  { account: account.partnerPayable(partnerId), amount: -positive(amount) },
  { account: account.partnerPayouts, amount },
];

const negate = (e: Entry): Entry => ({ account: e.account, amount: -e.amount });
