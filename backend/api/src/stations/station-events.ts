import type { ConnectorStatus } from '@prisma/client';

/**
 * The part of `@zeus/ocpp-contracts` the API reads. The lib ships TS sources
 * for Node type stripping; the API is built by tsc to CommonJS and cannot
 * import it. ponytail: duplicated shape, share it once the lib has a build.
 */
/** `CSMS_ALIVE` from `@zeus/ocpp-contracts`: refreshed by the adapter, TTL 2 min. */
export const CSMS_ALIVE_KEY = 'csms:alive';

export type StationEvent =
  | { type: 'StationConnected' | 'StationDisconnected'; stationId: string }
  | { type: 'ConnectorStatusChanged'; stationId: string; connectorId: number; status: string };

export function parseEvent(json: string): StationEvent | null {
  const e = JSON.parse(json) as Partial<Record<string, unknown>>;
  if (typeof e.stationId !== 'string') return null;
  if (e.type === 'StationConnected' || e.type === 'StationDisconnected') {
    return { type: e.type, stationId: e.stationId };
  }
  if (e.type === 'ConnectorStatusChanged' && typeof e.connectorId === 'number' && typeof e.status === 'string') {
    return { type: e.type, stationId: e.stationId, connectorId: e.connectorId, status: e.status };
  }
  return null;
}

/** OCPP 1.6 ChargePointStatus → OpenAPI `ConnectorStatus`. */
const STATUS: Record<string, ConnectorStatus> = {
  Available: 'available',
  Preparing: 'occupied',
  SuspendedEVSE: 'occupied',
  SuspendedEV: 'occupied',
  Finishing: 'occupied',
  Reserved: 'occupied',
  Charging: 'charging',
  Unavailable: 'unavailable',
  Faulted: 'faulted',
};

export const connectorStatus = (ocpp: string): ConnectorStatus | undefined => STATUS[ocpp];
