import { holdFor, stopReason } from './session-money';

describe('session money', () => {
  it('hold = amount limit, or energy × tariff rounded up', () => {
    expect(holdFor({ amount: 200_000 }, 15_000n)).toBe(200_000n);
    expect(holdFor({ energyWh: 10_000 }, 15_000n)).toBe(150_000n); // 10 kWh × 150 ₸
    expect(holdFor({ energyWh: 1_001 }, 10_000n)).toBe(10_010n);
    expect(holdFor({ energyWh: 1_000 }, 10_001n)).toBe(10_001n);
    expect(holdFor({ energyWh: 1_001 }, 10_001n)).toBe(10_012n); // 10 011.001 → up
  });

  const base = {
    holdAmount: 100_000n,
    cost: 50_000n,
    prevCost: 45_000n,
    energyWh: 5_000,
    prevEnergyWh: 4_500,
    limitEnergyWh: null,
    gapMs: null,
    intervalMs: null,
  };

  it('keeps charging while the hold covers more than one more sample', () => {
    expect(stopReason(base)).toBeNull();
  });

  it('stops when the next sample would run past the hold', () => {
    expect(stopReason({ ...base, cost: 95_000n, prevCost: 90_000n })).toBe('low_balance');
    expect(stopReason({ ...base, cost: 100_000n, prevCost: 100_000n })).toBe('low_balance'); // capped
  });

  it('energy limit: stops as limit_reached when the next sample would pass it, not as low_balance', () => {
    // 1 kWh at 120 ₸: hold 12 000 = cost of the whole limit; 444 Wh per sample (manual test, step 6).
    const kwh = { ...base, holdAmount: 12_000n, limitEnergyWh: 1_000 };
    expect(stopReason({ ...kwh, energyWh: 444, prevEnergyWh: 0, cost: 5_328n, prevCost: 0n })).toBeNull();
    expect(stopReason({ ...kwh, energyWh: 889, prevEnergyWh: 444, cost: 10_668n, prevCost: 5_328n })).toBe(
      'limit_reached',
    );
    expect(stopReason({ ...base, energyWh: 10_000, limitEnergyWh: 10_000 })).toBe('limit_reached');
    expect(stopReason({ ...base, energyWh: 9_000, prevEnergyWh: 9_000, limitEnergyWh: 10_000 })).toBeNull();
  });

  it('after an outage the catch-up jump is scaled to one usual sample (manual test, step 11)', () => {
    // 10 s samples of 444 Wh / 53.28 ₸; adapter down 70 s, then 8000 → 11 111 Wh in one jump.
    const jump = {
      ...base,
      holdAmount: 150_000n,
      prevCost: 96_000n,
      cost: 133_332n,
      prevEnergyWh: 8_000,
      energyWh: 11_111,
    };
    expect(stopReason({ ...jump, gapMs: 70_000, intervalMs: 10_000 })).toBeNull(); // 166 ₸ left > ~53 ₸
    expect(stopReason({ ...jump, gapMs: 70_000, intervalMs: 70_000 })).toBe('low_balance'); // no shorter pace known
    expect(stopReason({ ...jump, cost: 146_000n, gapMs: 70_000, intervalMs: 10_000 })).toBe('low_balance');
    const kwh = { ...jump, holdAmount: 600_000n, limitEnergyWh: 12_000 };
    expect(stopReason({ ...kwh, gapMs: 70_000, intervalMs: 10_000 })).toBeNull(); // 889 Wh left > ~445
    expect(stopReason({ ...kwh, energyWh: 11_700, gapMs: 70_000, intervalMs: 10_000 })).toBe('limit_reached');
  });

  it('sessions without a hold (before the ledger) are left alone', () => {
    expect(stopReason({ ...base, holdAmount: 0n, cost: 0n, prevCost: 0n })).toBeNull();
  });
});
