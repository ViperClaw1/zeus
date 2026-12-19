import { stopReason } from './session-money';

describe('session money', () => {
  const base = { holdAmount: 0n, cost: 50_000n, prevCost: 45_000n, socPercent: null, gapMs: null, intervalMs: null };

  it('keeps charging while the wallet covers one more sample and 100 ₸', () => {
    expect(stopReason(base, 65_001n)).toBeNull();
  });

  it('stops when the next sample would leave less than 100 ₸; a top-up moves the border', () => {
    expect(stopReason(base, 65_000n)).toBe('low_balance');
    expect(stopReason(base, 40_000n)).toBe('low_balance'); // already past the wallet
    expect(stopReason(base, 165_000n)).toBeNull();
  });

  it('no growth: stops at exactly 100 ₸ left', () => {
    expect(stopReason({ ...base, prevCost: 50_000n }, 60_001n)).toBeNull();
    expect(stopReason({ ...base, prevCost: 50_000n }, 60_000n)).toBe('low_balance');
  });

  it('battery at 100% → battery_full, whatever the balance', () => {
    expect(stopReason({ ...base, socPercent: 99 }, 1_000_000n)).toBeNull();
    expect(stopReason({ ...base, socPercent: 100 }, 1_000_000n)).toBe('battery_full');
    expect(stopReason({ ...base, socPercent: 100 }, null)).toBe('battery_full');
  });

  it('after an outage the catch-up jump is scaled to one usual sample (manual test, step 11)', () => {
    // 10 s samples of 53.28 ₸; adapter down 70 s, then one jump. 160 000 − 100 ₸ = 150 000 to spend.
    const jump = { ...base, prevCost: 96_000n, cost: 133_332n, gapMs: 70_000 };
    expect(stopReason({ ...jump, intervalMs: 10_000 }, 160_000n)).toBeNull(); // 166 ₸ left > ~53 ₸
    expect(stopReason({ ...jump, intervalMs: 70_000 }, 160_000n)).toBe('low_balance'); // no shorter pace known
    expect(stopReason({ ...jump, cost: 146_000n, intervalMs: 10_000 }, 160_000n)).toBe('low_balance');
  });

  it('a session started with a hold runs on the hold, not on the wallet', () => {
    expect(stopReason({ ...base, holdAmount: 60_000n }, 0n)).toBeNull();
    expect(stopReason({ ...base, holdAmount: 55_000n }, 1_000_000n)).toBe('low_balance');
  });

  it('nobody pays (deleted account) → never low_balance', () => {
    expect(stopReason(base, null)).toBeNull();
  });
});
