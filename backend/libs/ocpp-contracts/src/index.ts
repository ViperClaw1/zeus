import { z } from 'zod';

/** Redis Streams between API and CSMS (ADR-0012, architecture §2.2). */
export const STREAMS = {
  events: 'ocpp.events',
  commands: 'ocpp.commands',
  commandResults: 'ocpp.command-results',
} as const;

/**
 * Set by the CSMS adapter after every successful poll of SteVe, expires in
 * 2 min. Missing → the adapter or SteVe is down and no station status can be
 * trusted: the API shows every station offline (spec stations-map, «Нет связи»).
 */
export const CSMS_ALIVE = { key: 'csms:alive', ttlSec: 120 } as const;

/** OCPP 1.6 ChargePointStatus. */
export const ConnectorStatus = z.enum([
  'Available',
  'Preparing',
  'Charging',
  'SuspendedEVSE',
  'SuspendedEV',
  'Finishing',
  'Reserved',
  'Unavailable',
  'Faulted',
]);
export type ConnectorStatus = z.infer<typeof ConnectorStatus>;

const base = {
  /** Deterministic: the same fact always gets the same id, so consumers can dedupe. */
  eventId: z.string().min(1),
  stationId: z.string().min(1),
  occurredAt: z.iso.datetime({ offset: true }),
};

export const StationConnected = z.object({ ...base, type: z.literal('StationConnected') });
export const StationDisconnected = z.object({ ...base, type: z.literal('StationDisconnected') });

export const ConnectorStatusChanged = z.object({
  ...base,
  type: z.literal('ConnectorStatusChanged'),
  /** 0 = the whole station (OCPP 1.6 §4.9). */
  connectorId: z.number().int().min(0),
  status: ConnectorStatus,
  errorCode: z.string(),
  /** SCU EVMS codes 600–971 arrive here, if the station sends them (stations.md). */
  vendorErrorCode: z.string().optional(),
});

export const OcppEvent = z.discriminatedUnion('type', [StationConnected, StationDisconnected, ConnectorStatusChanged]);
export type OcppEvent = z.infer<typeof OcppEvent>;
