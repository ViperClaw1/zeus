import { Injectable } from '@nestjs/common';
import { type ChargingSession, Prisma, type SessionStatus } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';
import type { TransactionEvent } from './session-events';
import type { MeterState } from './session-money';

type Of<T extends TransactionEvent['type']> = Extract<TransactionEvent, { type: T }>;

const withStation = {
  station: { select: { ocppId: true, online: true, enabled: true, pricePerKwh: true } },
} satisfies Prisma.ConnectorInclude;
export type StartTarget = Prisma.ConnectorGetPayload<{ include: typeof withStation }>;
export const PAGE = 20;

/**
 * Session transitions driven by the station (spec charging-session). Each is
 * one conditional UPDATE: the WHERE is the state machine, so a replayed or
 * late event matches no row and changes nothing. Returns the rows changed.
 */
/** OpenAPI `SessionClient`: who charged. */
export type SessionClient = { id: string; phone: string; name: string | null };

@Injectable()
export class SessionsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findByKey(userId: string, idempotencyKey: string): Promise<ChargingSession | null> {
    return this.prisma.chargingSession.findUnique({ where: { userId_idempotencyKey: { userId, idempotencyKey } } });
  }

  connector(id: string): Promise<StartTarget | null> {
    return this.prisma.connector.findUnique({ where: { id }, include: withStation });
  }

  /** Throws P2002: the connector is busy, the user is already charging, or a racing retry has the same key. */
  create(data: Prisma.ChargingSessionUncheckedCreateInput): Promise<ChargingSession> {
    return this.prisma.chargingSession.create({ data });
  }

  async hasActive(userId: string): Promise<boolean> {
    return (await this.prisma.chargingSession.count({ where: { userId, activeConnectorId: { not: null } } })) > 0;
  }

  /**
   * Final sessions not paid yet. `settle` marks one and runs `post` in the same
   * transaction: exactly once, and a crash in between leaves it for the next
   * sweep. `post` returns the sum taken: it becomes the session's final cost.
   */
  async unsettled(): Promise<string[]> {
    const rows = await this.prisma.chargingSession.findMany({
      where: settleable,
      select: { id: true },
      take: 100,
    });
    return rows.map((r) => r.id);
  }

  settle(id: string, post: (tx: Prisma.TransactionClient, row: ChargingSession) => Promise<bigint>): Promise<boolean> {
    return this.prisma.$transaction(async (tx) => {
      const marked = await tx.chargingSession.updateMany({
        where: { ...settleable, id },
        data: { settledAt: new Date() },
      });
      if (!marked.count) return false;
      const row = await tx.chargingSession.findUniqueOrThrow({ where: { id } });
      const cost = await post(tx, row);
      if (cost !== row.cost) await tx.chargingSession.update({ where: { id }, data: { cost } });
      return true;
    });
  }

  byId(id: string): Promise<ChargingSession | null> {
    return this.prisma.chargingSession.findUnique({ where: { id } });
  }

  /** Own session only: a foreign id is just not found (rule 3 spirit, for clients). */
  find(userId: string, id: string): Promise<ChargingSession | null> {
    return this.prisma.chargingSession.findFirst({ where: { id, userId } });
  }

  /** Newest first; cursor = id of the last row of the previous page. */
  list(where: { userId: string } | { stationId: string }, cursor?: string): Promise<ChargingSession[]> {
    return this.prisma.chargingSession.findMany({
      where,
      orderBy: [{ startedAt: 'desc' }, { id: 'desc' }],
      take: PAGE + 1,
      ...(cursor ? { cursor: { id: cursor }, skip: 1 } : {}),
    });
  }

  /** Session id → who charged; a deleted account is not in the map. */
  async clientsOf(ids: string[]): Promise<Map<string, SessionClient>> {
    const rows = await this.prisma.chargingSession.findMany({
      where: { id: { in: ids }, userId: { not: null } },
      select: { id: true, user: { select: { id: true, phone: true, name: true } } },
    });
    return new Map(rows.flatMap((r) => (r.user ? [[r.id, r.user] as const] : [])));
  }

  /** Guarded transition: changes the row only while it is in one of `from`. */
  async transition(
    id: string,
    from: SessionStatus[],
    data: Prisma.ChargingSessionUpdateManyMutationInput,
  ): Promise<number> {
    return (await this.prisma.chargingSession.updateMany({ where: { id, status: { in: from } }, data })).count;
  }

  /** No TransactionStarted within the deadline → failed, connector freed. Returns the ids. */
  async expireStarts(createdBefore: Date): Promise<string[]> {
    const rows = await this.prisma.chargingSession.updateManyAndReturn({
      where: { status: { in: ['pending', 'authorized'] }, startedAt: { lt: createdBefore } },
      data: { ...ended('start_timeout'), status: 'failed' },
      select: { id: true },
    });
    return rows.map((r) => r.id);
  }

  /**
   * Station offline since before `offlineBefore` with no StopTransaction →
   * failed `station_offline`, closed on the last MeterValues (energy already
   * stored). A StopTransaction that arrives later still records the final
   * energy (`stopped` accepts failed). Manual review: runbooks/station-offline.
   */
  async failOffline(offlineBefore: Date): Promise<string[]> {
    const rows = await this.prisma.chargingSession.updateManyAndReturn({
      where: {
        status: { in: ['charging', 'stopping'] },
        station: { online: false, offlineSince: { lt: offlineBefore } },
      },
      data: { ...ended('station_offline'), status: 'failed' },
      select: { id: true },
    });
    return rows.map((r) => r.id);
  }

  /**
   * The connector turned `available` after the session started and stayed so
   * since before `availableBefore`, with no StopTransaction: the station lost
   * the transaction (reboot, power loss). → failed `station_reset`, closed on
   * the last MeterValues, like `station_offline`. The grace covers a normal
   * stop whose Available outruns TransactionStopped (adapter polls SteVe).
   */
  async failReset(availableBefore: Date): Promise<string[]> {
    const rows = await this.prisma.$queryRaw<{ id: string }[]>`
      UPDATE charging_sessions s SET
        status = 'failed', failure_reason = 'station_reset', ended_at = now(),
        active_connector_id = NULL, power_w = 0
      FROM connectors c
      WHERE c.id = s.connector_id AND s.status IN ('charging', 'stopping')
        AND c.status = 'available' AND c.status_at > s.started_at AND c.status_at < ${availableBefore}
      RETURNING s.id`;
    return rows.map((r) => r.id);
  }

  /**
   * The station started after its session had failed (late start, cancel).
   * Ties the transaction to that session so the stop and energy land there;
   * returns the session id to send RemoteStop for, or null.
   */
  async adoptLateStart(e: Of<'TransactionStarted'>): Promise<string | null> {
    const where = {
      idTag: e.idTag,
      status: 'failed' as const,
      ocppTransactionId: null,
      station: { ocppId: e.stationId },
    };
    const session = await this.prisma.chargingSession.findFirst({ where, select: { id: true } });
    if (!session) return null;
    const res = await this.prisma.chargingSession.updateMany({
      where: { ...where, id: session.id },
      data: { ocppTransactionId: e.transactionId, meterStartWh: e.meterStartWh },
    });
    return res.count ? session.id : null;
  }

  /** authorized → charging. The session is found by its own idTag on that connector. Returns its id or null. */
  async started(e: Of<'TransactionStarted'>): Promise<string | null> {
    const [row] = await this.prisma.chargingSession.updateManyAndReturn({
      where: {
        idTag: e.idTag,
        status: { in: ['pending', 'authorized'] },
        station: { ocppId: e.stationId },
        connector: { ocppConnectorId: e.connectorId },
      },
      data: { status: 'charging', ocppTransactionId: e.transactionId, meterStartWh: e.meterStartWh },
      select: { id: true },
    });
    return row?.id ?? null;
  }

  /**
   * Live values; an older sample than the stored one is ignored. Energy =
   * register − meterStart; cost = energy × tariff, rounded.
   * Returns the updated session with the cost before this sample (the join on
   * `old` sees the pre-update row), or null when nothing matched.
   */
  async meter(e: Of<'MeterValuesReceived'>): Promise<MeteredRow | null> {
    // not COALESCE(GREATEST(...)): GREATEST skips NULLs and would zero the energy
    const energy = Prisma.sql`CASE WHEN ${e.energyWh ?? null}::int IS NULL THEN old.energy_wh
                         ELSE GREATEST(${e.energyWh ?? null}::int - old.meter_start_wh, 0) END`;
    // ms since the previous sample; NULL for the first one
    const gap = Prisma.sql`(EXTRACT(EPOCH FROM (${e.occurredAt}::timestamptz - old.last_meter_at)) * 1000)::int`;
    const rows = await this.prisma.$queryRaw<MeteredRow[]>`
      UPDATE charging_sessions s SET
        energy_wh = ${energy},
        cost = ${costOf(energy)},
        power_w = COALESCE(${e.powerW ?? null}::int, s.power_w),
        soc_percent = COALESCE(${e.socPercent ?? null}::int, s.soc_percent),
        last_meter_at = ${e.occurredAt},
        meter_interval_ms = LEAST(old.meter_interval_ms, ${gap})
      FROM stations st, charging_sessions old
      WHERE old.id = s.id AND st.id = s.station_id AND st.ocpp_id = ${e.stationId}
        AND s.ocpp_transaction_id = ${e.transactionId}
        AND s.status IN ('charging', 'stopping')
        AND (s.last_meter_at IS NULL OR s.last_meter_at < ${e.occurredAt})
      RETURNING s.id, s.status, s.hold_amount AS "holdAmount", s.cost, old.cost AS "prevCost",
        s.user_id AS "userId", s.soc_percent AS "socPercent",
        ${gap} AS "gapMs", s.meter_interval_ms AS "intervalMs"`;
    return rows[0] ?? null;
  }

  /** The failed session of this transaction: the station may come back still charging (offline > 10 min, reset). */
  async failedByTransaction(e: { stationId: string; transactionId: number }): Promise<string | null> {
    const row = await this.prisma.chargingSession.findFirst({
      where: { status: 'failed', ocppTransactionId: e.transactionId, station: { ocppId: e.stationId } },
      select: { id: true },
    });
    return row?.id ?? null;
  }

  /**
   * charging | stopping → completed, final energy and cost from meterStop;
   * frees the connector. A failed session that adopted a late start keeps
   * `failed` but gets the energy (manual review, runbooks/station-offline).
   * A settled session keeps its cost: that is what the wallet paid.
   * Returns the sessions to settle; `unpaid` — tiyn of energy that came after the settlement.
   */
  async stopped(e: Of<'TransactionStopped'>): Promise<{ id: string; unpaid: bigint }[]> {
    const energy = Prisma.sql`GREATEST(${e.meterStopWh}::int - COALESCE(s.meter_start_wh, ${e.meterStopWh}::int), 0)`;
    return this.prisma.$queryRaw<{ id: string; unpaid: bigint }[]>`
      UPDATE charging_sessions s SET
        status = CASE WHEN s.status = 'failed' THEN s.status ELSE 'completed' END,
        energy_wh = ${energy},
        cost = CASE WHEN s.settled_at IS NULL THEN ${costOf(energy)} ELSE s.cost END,
        power_w = 0,
        ended_at = ${e.occurredAt},
        active_connector_id = NULL
      FROM stations st
      WHERE st.id = s.station_id AND st.ocpp_id = ${e.stationId} AND s.ocpp_transaction_id = ${e.transactionId}
        AND s.status IN ('charging', 'stopping', 'failed')
      RETURNING s.id, ${costOf(Prisma.sql`s.energy_wh`)} - s.cost AS unpaid`;
  }
}

export interface MeteredRow extends MeterState {
  id: string;
  status: SessionStatus;
  userId: string | null;
}

/** Tiyn: Wh × tiyn/kWh / 1000, half up; never above the hold if there is one (LEAST skips NULL). */
const costOf = (energyWh: Prisma.Sql) =>
  Prisma.sql`LEAST((${energyWh}::bigint * s.price_per_kwh + 500) / 1000, NULLIF(s.hold_amount, 0))`;

const settleable = {
  status: { in: ['completed', 'failed'] },
  settledAt: null,
  userId: { not: null },
} satisfies Prisma.ChargingSessionWhereInput;

/** Fields of any final transition: the connector is free again. */
export const ended = (failureReason?: string) => ({
  endedAt: new Date(),
  activeConnectorId: null,
  powerW: 0,
  ...(failureReason ? { failureReason } : {}),
});
