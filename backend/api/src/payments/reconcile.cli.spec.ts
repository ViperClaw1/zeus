import { almatyDay } from './reconcile.cli';

describe('ledger:reconcile --date', () => {
  it('an Almaty day is 19:00 UTC the day before to 19:00 UTC; no date → yesterday in Almaty', () => {
    expect(almatyDay('2026-12-25').map((d) => d.toISOString())).toEqual([
      '2026-12-24T19:00:00.000Z',
      '2026-12-25T19:00:00.000Z',
    ]);
    // 20:00 UTC is 26 Dec 01:00 in Almaty: yesterday is the 25th.
    expect(almatyDay(undefined, new Date('2026-12-25T20:00:00Z'))[0].toISOString()).toBe('2026-12-24T19:00:00.000Z');
    expect(() => almatyDay('25.12.2026')).toThrow(/usage/);
    expect(() => almatyDay('2026-13-40')).toThrow(/usage/);
  });
});
