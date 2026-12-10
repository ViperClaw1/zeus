import { Injectable } from '@nestjs/common';
import { PrismaService } from '../infra/infra.module';
import type { TransactionEvent } from './session-events';

type Of<T extends TransactionEvent['type']> = Extract<TransactionEvent, { type: T }>;

/**
 * Session transitions driven by the station (spec charging-session). Each is
 * one conditional UPDATE: the WHERE is the state machine, so a replayed or
 * late event matches no row and changes nothing. Returns the rows changed.
 */
@Injectable()
export class SessionsRepository {
  constructor(private readonly prisma: PrismaService) {}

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
   * connector. Money (capture, receipt, partner share) joins here with the
   * ledger in Н6.
   */
  stopped(e: Of<'TransactionStopped'>): Promise<number> {
    return this.prisma.$executeRaw`
      UPDATE charging_sessions s SET
        status = 'completed',
        energy_wh = GREATEST(${e.meterStopWh}::int - COALESCE(s.meter_start_wh, ${e.meterStopWh}::int), 0),
        power_w = 0,
        ended_at = ${e.occurredAt},
        active_connector_id = NULL
      FROM stations st
      WHERE st.id = s.station_id AND st.ocpp_id = ${e.stationId} AND s.ocpp_transaction_id = ${e.transactionId}
        AND s.status IN ('charging', 'stopping')`;
  }
}
