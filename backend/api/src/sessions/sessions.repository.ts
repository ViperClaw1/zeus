import { Injectable } from '@nestjs/common';
import type { ChargingSession, Prisma, SessionStatus } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';
import type { TransactionEvent } from './session-events';

type Of<T extends TransactionEvent['type']> = Extract<TransactionEvent, { type: T }>;

const withStation = { station: { select: { ocppId: true, online: true } } } satisfies Prisma.ConnectorInclude;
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

  /** Throws P2002 on `active_connector_id` (busy) or `(user_id, idempotency_key)` (a racing retry). */
  create(data: Prisma.ChargingSessionUncheckedCreateInput): Promise<ChargingSession> {
    return this.prisma.chargingSession.create({ data });
  }

  /** Own session only: a foreign id is just not found (rule 3 spirit, for clients). */
  find(userId: string, id: string): Promise<ChargingSession | null> {
    return this.prisma.chargingSession.findFirst({ where: { id, userId } });
  }

  /** Newest first; cursor = id of the last row of the previous page. */
  list(userId: string, cursor?: string): Promise<ChargingSession[]> {
    return this.prisma.chargingSession.findMany({
      where: { userId },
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

  /** No TransactionStarted within the deadline → failed, connector freed. */
  async expireStarts(createdBefore: Date): Promise<number> {
    const res = await this.prisma.chargingSession.updateMany({
      where: { status: { in: ['pending', 'authorized'] }, startedAt: { lt: createdBefore } },
      data: { ...ended('start_timeout'), status: 'failed' },
    });
    return res.count;
  }

  /**
   * Station offline since before `offlineBefore` with no StopTransaction →
   * failed `station_offline`, closed on the last MeterValues (energy already
   * stored). A StopTransaction that arrives later still records the final
   * energy (`stopped` accepts failed). Manual review: runbooks/station-offline.
   */
  async failOffline(offlineBefore: Date): Promise<number> {
    const res = await this.prisma.chargingSession.updateMany({
      where: {
        status: { in: ['charging', 'stopping'] },
        station: { online: false, offlineSince: { lt: offlineBefore } },
      },
      data: { ...ended('station_offline'), status: 'failed' },
    });
    return res.count;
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

  /** authorized → charging. The session is found by its own idTag on that connector. */
  async started(e: Of<'TransactionStarted'>): Promise<number> {
    const res = await this.prisma.chargingSession.updateMany({
      where: {
        idTag: e.idTag,
        status: { in: ['pending', 'authorized'] },
        station: { ocppId: e.stationId },
        connector: { ocppConnectorId: e.connectorId },
      },
      data: { status: 'charging', ocppTransactionId: e.transactionId, meterStartWh: e.meterStartWh },
    });
    return res.count;
  }

  /** Live values; an older sample than the stored one is ignored. Energy = register − meterStart. */
  meter(e: Of<'MeterValuesReceived'>): Promise<number> {
    return this.prisma.$executeRaw`
      UPDATE charging_sessions s SET
        -- not COALESCE(GREATEST(...)): GREATEST skips NULLs and would zero the energy
        energy_wh = CASE WHEN ${e.energyWh ?? null}::int IS NULL THEN s.energy_wh
                         ELSE GREATEST(${e.energyWh ?? null}::int - s.meter_start_wh, 0) END,
        power_w = COALESCE(${e.powerW ?? null}::int, s.power_w),
        soc_percent = COALESCE(${e.socPercent ?? null}::int, s.soc_percent),
        last_meter_at = ${e.occurredAt}
      FROM stations st
      WHERE st.id = s.station_id AND st.ocpp_id = ${e.stationId} AND s.ocpp_transaction_id = ${e.transactionId}
        AND s.status IN ('charging', 'stopping')
        AND (s.last_meter_at IS NULL OR s.last_meter_at < ${e.occurredAt})`;
  }

  /**
   * charging | stopping → completed, final energy from meterStop; frees the
   * connector. A failed session that adopted a late start keeps `failed` but
   * gets the energy (manual review, runbooks/station-offline). Money (capture, receipt, partner share) joins here with the
   * ledger in Н6.
   */
  stopped(e: Of<'TransactionStopped'>): Promise<number> {
    return this.prisma.$executeRaw`
      UPDATE charging_sessions s SET
        status = CASE WHEN s.status = 'failed' THEN s.status ELSE 'completed' END,
        energy_wh = GREATEST(${e.meterStopWh}::int - COALESCE(s.meter_start_wh, ${e.meterStopWh}::int), 0),
        power_w = 0,
        ended_at = ${e.occurredAt},
        active_connector_id = NULL
      FROM stations st
      WHERE st.id = s.station_id AND st.ocpp_id = ${e.stationId} AND s.ocpp_transaction_id = ${e.transactionId}
        AND s.status IN ('charging', 'stopping', 'failed')`;
  }
}

/** Fields of any final transition: the connector is free again. */
export const ended = (failureReason?: string) => ({
  endedAt: new Date(),
  activeConnectorId: null,
  powerW: 0,
  ...(failureReason ? { failureReason } : {}),
});
