import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';
import type { StatsUnit } from './period';
import { SESSION_MONEY } from '../sessions/session-revenue';

export interface BucketRow {
  /** Bucket start as an instant. */
  from: Date;
  revenue: bigint;
  energyWh: bigint;
  sessions: number;
  failedSessions: number;
  chargeSeconds: bigint;
}

export interface ConnectorRow {
  connectorId: string;
  ocppConnectorId: number;
  sessions: number;
  energyWh: bigint;
}

export interface StationRow {
  stationId: string;
  number: number;
  name: string;
  address: string | null;
  revenue: bigint;
  energyWh: bigint;
  sessions: number;
}

/**
 * The session's `revenue` entries (settlement and refunds, SESSION_MONEY), as month close
 * and the partner home count them. A lateral sum: never multiplies session rows.
 */
const REVENUE = Prisma.sql`LEFT JOIN LATERAL (
  SELECT COALESCE(SUM(e.amount), 0)::bigint AS revenue
  FROM ledger_transactions t
  JOIN ledger_entries e ON e.transaction_id = t.id AND e.account = 'revenue'
  WHERE ${SESSION_MONEY}) r ON true`;

/** Ended sessions (completed or failed) whose `ended_at` is in [from, to). */
const ended = (from: Date, to: Date) =>
  Prisma.sql`s.status IN ('completed', 'failed') AND s.ended_at >= ${from} AND s.ended_at < ${to}`;

// ponytail: scans by ended_at without an index; add (station_id, ended_at) when sessions reach ~10^5.
@Injectable()
export class StatsRepository {
  constructor(private readonly prisma: PrismaService) {}

  station(id: string): Promise<{ partnerId: string | null } | null> {
    return this.prisma.station.findUnique({ where: { id }, select: { partnerId: true } });
  }

  /** Per hour, day or month of Almaty time; buckets without sessions are absent. */
  async buckets(unit: StatsUnit, from: Date, to: Date, stationId?: string): Promise<BucketRow[]> {
    const rows = await this.prisma.$queryRaw<(Omit<BucketRow, 'from'> & { local: Date })[]>`
      SELECT date_trunc(${unit}, s.ended_at AT TIME ZONE 'UTC' + interval '5 hours') AS local,
             COALESCE(SUM(r.revenue), 0)::bigint AS revenue,
             COALESCE(SUM(s.energy_wh), 0)::bigint AS "energyWh",
             (COUNT(*) FILTER (WHERE s.status = 'completed'))::int AS sessions,
             (COUNT(*) FILTER (WHERE s.status = 'failed'))::int AS "failedSessions",
             COALESCE(SUM(EXTRACT(EPOCH FROM s.ended_at - s.started_at)), 0)::bigint AS "chargeSeconds"
      FROM charging_sessions s
      ${REVENUE}
      WHERE ${ended(from, to)} ${stationId ? Prisma.sql`AND s.station_id = ${stationId}::uuid` : Prisma.empty}
      GROUP BY 1`;
    // `local` is Almaty wall time read as UTC: shift back to the instant.
    return rows.map(({ local, ...r }) => ({ ...r, from: new Date(local.getTime() - 5 * 3600_000) }));
  }

  connectors(stationId: string, from: Date, to: Date): Promise<ConnectorRow[]> {
    return this.prisma.$queryRaw<ConnectorRow[]>`
      SELECT c.id AS "connectorId", c.ocpp_connector_id AS "ocppConnectorId",
             (COUNT(s.id) FILTER (WHERE s.status = 'completed'))::int AS sessions,
             COALESCE(SUM(s.energy_wh), 0)::bigint AS "energyWh"
      FROM connectors c
      LEFT JOIN charging_sessions s ON s.connector_id = c.id AND ${ended(from, to)}
      WHERE c.station_id = ${stationId}::uuid
      GROUP BY c.id
      ORDER BY c.ocpp_connector_id`;
  }

  stations(from: Date, to: Date): Promise<StationRow[]> {
    return this.prisma.$queryRaw<StationRow[]>`
      SELECT st.id AS "stationId", st.number, st.name, st.address,
             COALESCE(SUM(r.revenue), 0)::bigint AS revenue,
             COALESCE(SUM(s.energy_wh), 0)::bigint AS "energyWh",
             (COUNT(s.id) FILTER (WHERE s.status = 'completed'))::int AS sessions
      FROM stations st
      LEFT JOIN charging_sessions s ON s.station_id = st.id AND ${ended(from, to)}
      ${REVENUE}
      GROUP BY st.id
      ORDER BY revenue DESC, st.number`;
  }
}
