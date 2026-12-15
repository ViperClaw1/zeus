import { Injectable } from '@nestjs/common';
import { type ChargingSession, Prisma, type SessionStatus } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';
import type { TransactionEvent } from './session-events';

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
@Injectable()
export class SessionsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findByKey(userId: string, idempotencyKey: string): Promise<ChargingSession | null> {
    return this.prisma.chargingSession.findUnique({ where: { userId_idempotencyKey: { userId, idempotencyKey } } });
  }

  connector(id: string): Promise<StartTarget | null> {
    return this.prisma.connector.findUnique({ where: { id }, include: withStation });
  }

  /**
   * Session and its ledger hold in one transaction: no hold, no session.
   * Throws P2002 on `active_connector_id` (busy) or `(user_id, idempotency_key)`
   * (a racing retry), or whatever `hold` throws (insufficient funds).
   */
  createWithHold(
    data: Prisma.ChargingSessionUncheckedCreateInput,
    hold: (tx: Prisma.TransactionClient, row: ChargingSession) => Promise<unknown>,
  ): Promise<ChargingSession> {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.chargingSession.create({ data });
      await hold(tx, row);
      return row;
    });
  }

  /**
   * Final sessions whose hold is not settled yet. `settle` marks one and runs
   * `post` (capture or release) in the same transaction: exactly once, and a
   * crash in between leaves it for the next sweep.
   */
  async unsettled(): Promise<string[]> {
    const rows = await this.prisma.chargingSession.findMany({
      where: settleable,
      select: { id: true },
      take: 100,
    });
    return rows.map((r) => r.id);
  }

  settle(id: string, post: (tx: Prisma.TransactionClient, row: ChargingSession) => Promise<unknown>): Promise<boolean> {
    return this.prisma.$transaction(async (tx) => {
      const marked = await tx.chargingSession.updateMany({
        where: { ...settleable, id },
        data: { settledAt: new Date() },
      });
      if (!marked.count) return false;
      await post(tx, await tx.chargingSession.findUniqueOrThrow({ where: { id } }));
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
   * register − meterStart; cost = energy × tariff, rounded, capped at the hold.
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
        s.energy_wh AS "energyWh", old.energy_wh AS "prevEnergyWh", s.limit_energy_wh AS "limitEnergyWh",
        ${gap} AS "gapMs", s.meter_interval_ms AS "intervalMs"`;
    return rows[0] ?? null;
  }

  /**
   * charging | stopping → completed, final energy and cost from meterStop;
   * frees the connector. A failed session that adopted a late start keeps
   * `failed` but gets the energy (manual review, runbooks/station-offline).
   * Returns the session ids to settle.
   */
  async stopped(e: Of<'TransactionStopped'>): Promise<string[]> {
    const energy = Prisma.sql`GREATEST(${e.meterStopWh}::int - COALESCE(s.meter_start_wh, ${e.meterStopWh}::int), 0)`;
    const rows = await this.prisma.$queryRaw<{ id: string }[]>`
      UPDATE charging_sessions s SET
        status = CASE WHEN s.status = 'failed' THEN s.status ELSE 'completed' END,
        energy_wh = ${energy},
        cost = ${costOf(energy)},
        power_w = 0,
        ended_at = ${e.occurredAt},
        active_connector_id = NULL
      FROM stations st
      WHERE st.id = s.station_id AND st.ocpp_id = ${e.stationId} AND s.ocpp_transaction_id = ${e.transactionId}
        AND s.status IN ('charging', 'stopping', 'failed')
      RETURNING s.id`;
    return rows.map((r) => r.id);
  }
}

export interface MeteredRow {
  id: string;
  status: SessionStatus;
  holdAmount: bigint;
  cost: bigint;
  prevCost: bigint;
  energyWh: number;
  prevEnergyWh: number;
  gapMs: number | null;
  intervalMs: number | null;
  limitEnergyWh: number | null;
}

/** Tiyn: Wh × tiyn/kWh / 1000, half up, never above the hold (a sample past it is not charged). */
const costOf = (energyWh: Prisma.Sql) =>
  Prisma.sql`LEAST((${energyWh}::bigint * s.price_per_kwh + 500) / 1000, s.hold_amount)`;

const settleable = {
  status: { in: ['completed', 'failed'] },
  settledAt: null,
  holdAmount: { gt: 0 },
  userId: { not: null },
} satisfies Prisma.ChargingSessionWhereInput;

/** Fields of any final transition: the connector is free again. */
export const ended = (failureReason?: string) => ({
  endedAt: new Date(),
  activeConnectorId: null,
  powerW: 0,
  ...(failureReason ? { failureReason } : {}),
});
