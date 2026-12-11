import { holdFor, stopReason } from './session-money';

describe('session money', () => {
  it('hold = amount limit, or energy × tariff rounded up', () => {
    expect(holdFor({ amount: 200_000 }, 15_000n)).toBe(200_000n);
    expect(holdFor({ energyWh: 10_000 }, 15_000n)).toBe(150_000n); // 10 kWh × 150 ₸
    expect(holdFor({ energyWh: 1_001 }, 10_000n)).toBe(10_010n);
    expect(holdFor({ energyWh: 1_000 }, 10_001n)).toBe(10_001n);
    expect(holdFor({ energyWh: 1_001 }, 10_001n)).toBe(10_012n); // 10 011.001 → up
  });

  const base = { holdAmount: 100_000n, cost: 50_000n, prevCost: 45_000n, energyWh: 5_000, limitEnergyWh: null };

  it('keeps charging while the hold covers more than one more sample', () => {
    expect(stopReason(base)).toBeNull();
  });

  it('stops when the next sample would run past the hold', () => {
    expect(stopReason({ ...base, cost: 95_000n, prevCost: 90_000n })).toBe('low_balance');
    expect(stopReason({ ...base, cost: 100_000n, prevCost: 100_000n })).toBe('low_balance'); // capped
  });

  it('stops on the energy limit first', () => {
    expect(stopReason({ ...base, energyWh: 10_000, limitEnergyWh: 10_000 })).toBe('limit_reached');
  });

  it('sessions without a hold (before the ledger) are left alone', () => {
    expect(stopReason({ ...base, holdAmount: 0n, cost: 0n, prevCost: 0n })).toBeNull();
  });
});
