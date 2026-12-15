import { monthKey, parseMonth, shareOf } from './month';

describe('parseMonth', () => {
  it('Almaty month bounds; December rolls the year', () => {
    expect(parseMonth('2026-12')).toEqual({
      key: '2026-12',
      date: new Date('2026-12-01T00:00:00Z'),
      from: new Date('2026-11-30T19:00:00Z'),
      to: new Date('2026-12-31T19:00:00Z'),
    });
    expect(monthKey(parseMonth('2027-01')!.date)).toBe('2027-01');
  });

  it('rejects anything but YYYY-MM', () => {
    for (const bad of ['2026-13', '2026-1', '26-12', '2026-12-01', '']) expect(parseMonth(bad)).toBeNull();
  });
});

describe('shareOf', () => {
  it('customer example: 600 000 ₸ revenue, 200 000 ₸ opex, 50 % → 200 000 ₸', () => {
    expect(shareOf(60_000_000n, 20_000_000n, 5000)).toEqual({ base: 40_000_000n, share: 20_000_000n });
  });

  it('rounds down to a tiyn', () => {
    expect(shareOf(3n, 0n, 5000).share).toBe(1n);
  });

  it('base ≤ 0 → no share, nothing carried; no partner rate → 0', () => {
    expect(shareOf(100n, 300n, 5000)).toEqual({ base: -200n, share: 0n });
    expect(shareOf(100n, 100n, 5000).share).toBe(0n);
    expect(shareOf(100n, 0n, null).share).toBe(0n);
  });
});
