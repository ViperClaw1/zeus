/** A calendar month in Asia/Almaty (UTC+5, no DST since 2024). */
export interface Month {
  /** `YYYY-MM`, as in the URL. */
  key: string;
  /** First day, for DATE columns. */
  date: Date;
  /** [from, to): the month's instants. */
  from: Date;
  to: Date;
}

const MONTH = /^(\d{4})-(0[1-9]|1[0-2])$/;
const pad = (n: number) => String(n).padStart(2, '0');

export function parseMonth(key: string): Month | null {
  const m = MONTH.exec(key);
  if (!m) return null;
  const [y, mo] = [Number(m[1]), Number(m[2])];
  const next = mo === 12 ? `${y + 1}-01` : `${y}-${pad(mo + 1)}`;
  return {
    key,
    date: new Date(`${key}-01T00:00:00Z`),
    from: new Date(`${key}-01T00:00:00+05:00`),
    to: new Date(`${next}-01T00:00:00+05:00`),
  };
}

/** DATE column value → `YYYY-MM`. */
export const monthKey = (date: Date): string => date.toISOString().slice(0, 7);

/**
 * Spec partner-mode: base = revenue − opex; share = base × rate / 10 000 rounded
 * down to a tiyn when the base is positive, else 0 (no carry-over). No partner → 0.
 */
export function shareOf(revenue: bigint, opex: bigint, rateBp: number | null): { base: bigint; share: bigint } {
  const base = revenue - opex;
  return { base, share: base > 0n && rateBp ? (base * BigInt(rateBp)) / 10_000n : 0n };
}
