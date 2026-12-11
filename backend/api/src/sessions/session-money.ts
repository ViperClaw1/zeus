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
  limitEnergyWh: number | null;
}

/**
 * After a sample: stop now if the energy limit is reached, or if one more
 * sample at the same pace would run past the hold (decision 2026-12-10: stop
 * when the hold is used up, not 100 ₸ before it). Cost above the hold is not
 * charged (`cost` is capped in SQL).
 */
export function stopReason(s: MeterState): 'limit_reached' | 'low_balance' | null {
  if (s.limitEnergyWh !== null && s.energyWh >= s.limitEnergyWh) return 'limit_reached';
  if (s.holdAmount <= 0n) return null; // session from before the ledger
  const step = s.cost > s.prevCost ? s.cost - s.prevCost : 0n;
  return s.holdAmount - s.cost <= step ? 'low_balance' : null;
}
