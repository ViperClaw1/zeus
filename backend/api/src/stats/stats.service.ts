import { HttpStatus, Injectable } from '@nestjs/common';
import { ProblemException } from '../common/problem';
import { STATS_PERIODS, statsRange, type StatsPeriod, type StatsRange } from './period';
import { StatsRepository, type BucketRow } from './stats.repository';

/** OpenAPI `StatsTotals`. Money is tiyn as a JSON integer (exact below 2^53). */
export interface StatsTotals {
  revenue: number;
  energyWh: number;
  sessions: number;
  failedSessions: number;
  chargeSeconds: number;
}

interface StatsBucket {
  from: string;
  revenue: number;
  energyWh: number;
  sessions: number;
}

interface Stats {
  from: string;
  to: string;
  totals: StatsTotals;
  previous: StatsTotals;
  series: StatsBucket[];
}

export interface StationStats extends Stats {
  connectors: { connectorId: string; ocppConnectorId: number; sessions: number; energyWh: number }[];
}

export interface NetworkStats extends Stats {
  stations: {
    stationId: string;
    number: number;
    name: string;
    address: string | null;
    revenue: number;
    energyWh: number;
    sessions: number;
  }[];
}

/** Specs admin-panel and partner-mode: station card, partner statistics, finances. */
@Injectable()
export class StatsService {
  constructor(private readonly repo: StatsRepository) {}

  /** `partnerId` set → only that partner's station; a foreign one is 404 (rule 3). */
  async station(stationId: string, period: string, date?: string, partnerId?: string): Promise<StationStats> {
    const range = parse(period, date);
    const found = await this.repo.station(stationId);
    if (!found || (partnerId !== undefined && found.partnerId !== partnerId)) {
      throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    }
    const [base, connectors] = await Promise.all([
      this.base(range, stationId),
      this.repo.connectors(stationId, range.from, range.to),
    ]);
    return { ...base, connectors: connectors.map((c) => ({ ...c, energyWh: Number(c.energyWh) })) };
  }

  async network(period: string, date?: string): Promise<NetworkStats> {
    const range = parse(period, date);
    const [base, stations] = await Promise.all([this.base(range), this.repo.stations(range.from, range.to)]);
    return {
      ...base,
      stations: stations.map((s) => ({ ...s, revenue: Number(s.revenue), energyWh: Number(s.energyWh) })),
    };
  }

  private async base(range: StatsRange, stationId?: string): Promise<Stats> {
    const [rows, previous] = await Promise.all([
      this.repo.buckets(range.unit, range.from, range.to, stationId),
      this.repo.buckets(range.unit, range.previousFrom, range.from, stationId),
    ]);
    const byStart = new Map(rows.map((r) => [r.from.getTime(), r]));
    return {
      from: range.from.toISOString(),
      to: range.to.toISOString(),
      totals: totals(rows),
      previous: totals(previous),
      series: range.buckets.map((b) => {
        const r = byStart.get(b.getTime());
        return {
          from: b.toISOString(),
          revenue: Number(r?.revenue ?? 0n),
          energyWh: Number(r?.energyWh ?? 0n),
          sessions: r?.sessions ?? 0,
        };
      }),
    };
  }
}

function parse(period: string, date?: string): StatsRange {
  const range = STATS_PERIODS.includes(period) ? statsRange(period as StatsPeriod, date) : null;
  if (!range) throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
  return range;
}

function totals(rows: BucketRow[]): StatsTotals {
  let [revenue, energy, seconds, sessions, failed] = [0n, 0n, 0n, 0, 0];
  for (const r of rows) {
    revenue += r.revenue;
    energy += r.energyWh;
    seconds += r.chargeSeconds;
    sessions += r.sessions;
    failed += r.failedSessions;
  }
  return {
    revenue: Number(revenue),
    energyWh: Number(energy),
    sessions,
    failedSessions: failed,
    chargeSeconds: Number(seconds),
  };
}
