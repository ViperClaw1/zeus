/**
 * Transaction events of `@zeus/ocpp-contracts` the API reads (same reason for
 * the copy as in stations/station-events.ts). Bad shapes → null: logged and
 * acked by the consumer, a retry cannot fix them.
 */
export type TransactionEvent =
  | {
      type: 'TransactionStarted';
      stationId: string;
      occurredAt: Date;
      connectorId: number;
      transactionId: number;
      idTag: string;
      meterStartWh: number;
    }
  | {
      type: 'MeterValuesReceived';
      stationId: string;
      occurredAt: Date;
      transactionId: number;
      energyWh?: number | undefined;
      powerW?: number | undefined;
      socPercent?: number | undefined;
    }
  | {
      type: 'TransactionStopped';
      stationId: string;
      occurredAt: Date;
      transactionId: number;
      meterStopWh: number;
      reason?: string;
    };

const int = (v: unknown): v is number => Number.isInteger(v) && (v as number) >= 0;
const optInt = (v: unknown): number | undefined => (int(v) ? v : undefined);

export function parseTransactionEvent(e: Partial<Record<string, unknown>>): TransactionEvent | null {
  const occurredAt = new Date(typeof e.occurredAt === 'string' ? e.occurredAt : NaN);
  if (typeof e.stationId !== 'string' || !int(e.transactionId) || Number.isNaN(occurredAt.getTime())) return null;
  const base = { stationId: e.stationId, occurredAt, transactionId: e.transactionId };
  if (e.type === 'TransactionStarted') return started(e, base);
  if (e.type === 'MeterValuesReceived') {
    return {
      ...base,
      type: e.type,
      energyWh: optInt(e.energyWh),
      powerW: optInt(e.powerW),
      socPercent: optInt(e.socPercent),
    };
  }
  if (e.type === 'TransactionStopped' && int(e.meterStopWh)) {
    return {
      ...base,
      type: e.type,
      meterStopWh: e.meterStopWh,
      ...(typeof e.reason === 'string' ? { reason: e.reason } : {}),
    };
  }
  return null;
}

function started(
  e: Partial<Record<string, unknown>>,
  base: { stationId: string; occurredAt: Date; transactionId: number },
): TransactionEvent | null {
  if (!int(e.connectorId) || typeof e.idTag !== 'string' || !int(e.meterStartWh)) return null;
  return {
    ...base,
    type: 'TransactionStarted',
    connectorId: e.connectorId,
    idTag: e.idTag,
    meterStartWh: e.meterStartWh,
  };
}

export const isTransactionEvent = (type: unknown): boolean =>
  type === 'TransactionStarted' || type === 'MeterValuesReceived' || type === 'TransactionStopped';
