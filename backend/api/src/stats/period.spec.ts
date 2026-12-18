import { statsRange } from './period';

const iso = (d: Date) => d.toISOString();

describe('statsRange', () => {
  it('day: Almaty midnight to midnight, by hour, previous = yesterday', () => {
    const r = statsRange('day', '2026-12-18')!;
    expect(iso(r.from)).toBe('2026-12-17T19:00:00.000Z');
    expect(iso(r.to)).toBe('2026-12-18T19:00:00.000Z');
    expect(iso(r.previousFrom)).toBe('2026-12-16T19:00:00.000Z');
    expect(r.unit).toBe('hour');
    expect(r.buckets).toHaveLength(24);
    expect(iso(r.buckets[14]!)).toBe('2026-12-18T09:00:00.000Z'); // 14:00 in Almaty
  });

  it('week: Monday to Monday around a Friday', () => {
    const r = statsRange('week', '2026-12-18')!;
    expect(iso(r.from)).toBe('2026-12-13T19:00:00.000Z'); // Mon 14 Dec, 00:00 Almaty
    expect(iso(r.previousFrom)).toBe('2026-12-06T19:00:00.000Z');
    expect(r.buckets).toHaveLength(7);
    expect(statsRange('week', '2026-12-14')!.from).toEqual(r.from); // Monday itself
    expect(statsRange('week', '2026-12-20')!.from).toEqual(r.from); // Sunday
  });

  it('month and year: calendar months, across the year boundary', () => {
    const m = statsRange('month', '2026-01-31')!;
    expect(iso(m.from)).toBe('2025-12-31T19:00:00.000Z');
    expect(iso(m.to)).toBe('2026-01-31T19:00:00.000Z');
    expect(iso(m.previousFrom)).toBe('2025-11-30T19:00:00.000Z');
    expect(m.buckets).toHaveLength(31);
    const y = statsRange('year', '2026-06-01')!;
    expect(y.unit).toBe('month');
    expect(y.buckets).toHaveLength(12);
    expect(iso(y.buckets[1]!)).toBe('2026-01-31T19:00:00.000Z'); // 1 Feb
    expect(iso(y.previousFrom)).toBe('2024-12-31T19:00:00.000Z');
  });

  it('no date: today in Almaty, which is already tomorrow after 19:00 UTC', () => {
    expect(iso(statsRange('day', undefined, new Date('2026-12-18T20:00:00Z'))!.from)).toBe('2026-12-18T19:00:00.000Z');
  });

  it('rejects malformed and impossible dates', () => {
    expect(statsRange('day', '2026-02-30')).toBeNull();
    expect(statsRange('day', '18.12.2026')).toBeNull();
  });
});
