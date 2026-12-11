/** Money rules of a charging session (spec charging-session, «Остаток средств»). Tiyn, ADR-0007. */

/** No start with less than 100 ₸ in the wallet; also the smallest amount limit. */
export const MIN_START_TIYN = 10_000n;

/** Hold at start: the amount limit as is, or energy limit × tariff, rounded up. */
export function holdFor(limit: { amount?: number; energyWh?: number }, pricePerKwh: bigint): bigint {
  if (limit.amount !== undefined) return BigInt(limit.amount);
  return (BigInt(limit.energyWh ?? 0) * pricePerKwh + 999n) / 1000n;
}

export interface MeterState {
  holdAmount: bigint;
  cost: bigint;
  /** Cost before this sample. */
  prevCost: bigint;
  energyWh: number;
  /** Energy before this sample. */
  prevEnergyWh: number;
  limitEnergyWh: number | null;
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
function nextStep(delta: bigint, s: MeterState): bigint {
  if (delta <= 0n) return 0n;
  if (!s.gapMs || !s.intervalMs || s.intervalMs >= s.gapMs) return delta;
  const [i, g] = [BigInt(s.intervalMs), BigInt(s.gapMs)];
  return (delta * i + g - 1n) / g; // round up: stop a little early rather than overrun
}

/**
 * After a sample: stop now if one more sample at the same pace would run past
 * the limit (decision 2026-12-10: stop when the hold is used up, not 100 ₸
 * before it). Energy limit → judged by energy, `limit_reached`: its hold is
 * exactly limit × tariff, so the hold check alone would end it as
 * `low_balance` with money left. Amount limit → judged by the hold. Cost above
 * the hold is not charged (`cost` is capped in SQL).
 */
export function stopReason(s: MeterState): 'limit_reached' | 'low_balance' | null {
  if (s.limitEnergyWh !== null) {
    const step = nextStep(BigInt(s.energyWh - s.prevEnergyWh), s);
    return BigInt(s.limitEnergyWh - s.energyWh) <= step ? 'limit_reached' : null;
  }
  if (s.holdAmount <= 0n) return null; // session from before the ledger
  return s.holdAmount - s.cost <= nextStep(s.cost - s.prevCost, s) ? 'low_balance' : null;
}
