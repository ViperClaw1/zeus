/** Stats periods in Asia/Almaty (UTC+5, no DST since 2024), as in partners/month.ts. */
export type StatsPeriod = 'day' | 'week' | 'month' | 'year';
export type StatsUnit = 'hour' | 'day' | 'month';

export interface StatsRange {
  /** [from, to): the period; [previousFrom, from): the same period before it. */
  from: Date;
  to: Date;
  previousFrom: Date;
  unit: StatsUnit;
  /** Start of every hour, day or month of the period, in order. */
  buckets: Date[];
}

export const STATS_PERIODS: readonly string[] = ['day', 'week', 'month', 'year'];

const HOUR = 3600_000;
const DAY = 24 * HOUR;
const ALMATY = 5 * HOUR;
const DATE = /^(\d{4})-(\d{2})-(\d{2})$/;

/**
 * The calendar period containing `date` (`YYYY-MM-DD`, Almaty; default today).
 * Null for a malformed or impossible date. Dates are computed as Almaty wall
 * time in UTC fields, then shifted to instants.
 */
export function statsRange(period: StatsPeriod, date: string | undefined, now = new Date()): StatsRange | null {
  let wall: number;
  if (date === undefined) {
    const local = new Date(now.getTime() + ALMATY);
    wall = Date.UTC(local.getUTCFullYear(), local.getUTCMonth(), local.getUTCDate());
  } else {
    const m = DATE.exec(date);
    if (!m) return null;
    const [y, mo, d] = [Number(m[1]), Number(m[2]) - 1, Number(m[3])];
    wall = Date.UTC(y, mo, d);
    const check = new Date(wall);
    if (check.getUTCMonth() !== mo || check.getUTCDate() !== d) return null;
  }
  const w = new Date(wall);
  const [y, mo] = [w.getUTCFullYear(), w.getUTCMonth()];
  const span = (start: number, end: number, prev: number, unit: StatsUnit): StatsRange => {
    const buckets: Date[] = [];
    for (let t = start; t < end; t = next(t, unit)) buckets.push(new Date(t - ALMATY));
    return {
      from: new Date(start - ALMATY),
      to: new Date(end - ALMATY),
      previousFrom: new Date(prev - ALMATY),
      unit,
      buckets,
    };
  };
  switch (period) {
    case 'day':
      return span(wall, wall + DAY, wall - DAY, 'hour');
    case 'week': {
      const monday = wall - ((w.getUTCDay() + 6) % 7) * DAY;
      return span(monday, monday + 7 * DAY, monday - 7 * DAY, 'day');
    }
    case 'month':
      return span(Date.UTC(y, mo, 1), Date.UTC(y, mo + 1, 1), Date.UTC(y, mo - 1, 1), 'day');
    case 'year':
      return span(Date.UTC(y, 0, 1), Date.UTC(y + 1, 0, 1), Date.UTC(y - 1, 0, 1), 'month');
  }
}

function next(t: number, unit: StatsUnit): number {
  if (unit === 'hour') return t + HOUR;
  if (unit === 'day') return t + DAY;
  const d = new Date(t);
  return Date.UTC(d.getUTCFullYear(), d.getUTCMonth() + 1, 1);
}
