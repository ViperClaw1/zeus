import { z } from 'zod';

/**
 * Redis Streams between API and CSMS (ADR-0012, architecture §2.2). One JSON
 * per entry, in field `event` / `command` / `result` respectively.
 */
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

/** SteVe transaction pk = OCPP transactionId; unique per station. */
const transactionId = z.number().int().nonnegative();
const wh = z.number().int().nonnegative();

/**
 * StartTransaction accepted. The API matches it to a session by
 * (stationId, connectorId, idTag): RemoteStart does not return a transactionId.
 */
export const TransactionStarted = z.object({
  ...base,
  type: z.literal('TransactionStarted'),
  connectorId: z.number().int().min(1),
  transactionId,
  idTag: z.string().min(1).max(20),
  meterStartWh: wh,
});

/**
 * One sample. Values are absolute, so a replay is harmless; eventId =
 * (stationId, transactionId, sampledAt) drops duplicates SteVe stores (ADR-0005).
 */
export const MeterValuesReceived = z.object({
  ...base,
  type: z.literal('MeterValuesReceived'),
  connectorId: z.number().int().min(1),
  transactionId,
  /** `Energy.Active.Import.Register`, Wh. */
  energyWh: wh.optional(),
  /** `Power.Active.Import`, W. */
  powerW: wh.optional(),
  /** `SoC`, if the station sends it (hardware/stations.md). */
  socPercent: z.number().int().min(0).max(100).optional(),
});

export const TransactionStopped = z.object({
  ...base,
  type: z.literal('TransactionStopped'),
  transactionId,
  meterStopWh: wh,
  /** OCPP 1.6 StopTransaction.reason (`Local`, `Remote`, `EVDisconnected`, ...). */
  reason: z.string().optional(),
});

export const OcppEvent = z.discriminatedUnion('type', [
  StationConnected,
  StationDisconnected,
  ConnectorStatusChanged,
  TransactionStarted,
  MeterValuesReceived,
  TransactionStopped,
]);
export type OcppEvent = z.infer<typeof OcppEvent>;

const command = {
  /** Echoed in the result; the API's session id works. */
  correlationId: z.string().min(1),
  stationId: z.string().min(1),
  issuedAt: z.iso.datetime({ offset: true }),
};

export const RemoteStartTransaction = z.object({
  ...command,
  type: z.literal('RemoteStartTransaction'),
  connectorId: z.number().int().min(1),
  /** OCPP CiString20, one per session; the adapter registers it in SteVe first. */
  idTag: z.string().min(1).max(20),
});

export const RemoteStopTransaction = z.object({
  ...command,
  type: z.literal('RemoteStopTransaction'),
  transactionId,
});

/** Admin / partner «перезагрузка»; Soft stops transactions first (OCPP 1.6 §5.14). */
export const Reset = z.object({
  ...command,
  type: z.literal('Reset'),
  resetType: z.enum(['Soft', 'Hard']),
});

export const UnlockConnector = z.object({
  ...command,
  type: z.literal('UnlockConnector'),
  connectorId: z.number().int().min(1),
});

/**
 * Not OCPP, for the adapter itself: publish the link and the connector statuses
 * of this station again. The API sends it when a station is created or edited:
 * events of a station it did not know yet were dropped. No result, no expiry.
 */
export const ResendState = z.object({ ...command, type: z.literal('ResendState') });

export const OcppCommand = z.discriminatedUnion('type', [
  RemoteStartTransaction,
  RemoteStopTransaction,
  Reset,
  UnlockConnector,
  ResendState,
]);
export type OcppCommand = z.infer<typeof OcppCommand>;

/**
 * Written to `ocpp.command-results`. `Accepted`/`Rejected` come from the
 * station (UnlockConnector: `Unlocked` → Accepted, `UnlockFailed` /
 * `NotSupported` → Rejected with that reason); `Failed` = never reached it
 * (SteVe 400: tag blocked, station offline, no such transaction; or the 30 s
 * timeout) — see ADR-0005.
 */
export const CommandResult = z.object({
  correlationId: z.string().min(1),
  stationId: z.string().min(1),
  type: z.enum(['RemoteStartTransaction', 'RemoteStopTransaction', 'Reset', 'UnlockConnector']),
  status: z.enum(['Accepted', 'Rejected', 'Failed']),
  reason: z.string().optional(),
  occurredAt: z.iso.datetime({ offset: true }),
});
export type CommandResult = z.infer<typeof CommandResult>;
