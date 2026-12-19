/** Money rules of a charging session (spec charging-session, «Когда заканчивается зарядка»). Tiyn, ADR-0007. */

/** Charging stops with 100 ₸ left on the balance; a start needs more than that. */
export const RESERVE_TIYN = 10_000n;

export interface MeterState {
  /** > 0 only for a session started before 2026-12-19: it runs on its hold, not on the wallet. */
  holdAmount: bigint;
  cost: bigint;
  /** Cost before this sample. */
  prevCost: bigint;
  socPercent: number | null;
  /** ms since the previous sample (null for the first). */
  gapMs: number | null;
  /** Shortest gap seen in the session, ms. */
  intervalMs: number | null;
}

/**
 * This sample's growth scaled to one usual sample: after an outage the station
 * flushes its queue and the jump covers many intervals, which must not count
 * as the pace of the next one (it would stop the session a whole jump early).
 */
function nextStep(s: MeterState): bigint {
  const delta = s.cost - s.prevCost;
  if (delta <= 0n) return 0n;
  if (!s.gapMs || !s.intervalMs || s.intervalMs >= s.gapMs) return delta;
  const [i, g] = [BigInt(s.intervalMs), BigInt(s.gapMs)];
  return (delta * i + g - 1n) / g; // round up: stop a little early rather than overrun
}

/**
 * After a sample: stop on a full battery, or when one more sample at the same
 * pace would leave less than 100 ₸. `wallet` is read on every sample, so a
 * top-up while charging counts; null = nobody pays (the account is deleted).
 */
export function stopReason(s: MeterState, wallet: bigint | null): 'battery_full' | 'low_balance' | null {
  if (s.socPercent !== null && s.socPercent >= 100) return 'battery_full';
  const available = s.holdAmount > 0n ? s.holdAmount : wallet === null ? null : wallet - RESERVE_TIYN;
  if (available === null) return null;
  return available - s.cost <= nextStep(s) ? 'low_balance' : null;
}
