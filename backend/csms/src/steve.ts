import { createPool, type Pool, type RowDataPacket } from 'mysql2/promise';
import type { Config } from './config.ts';

/** What the adapter polls from SteVe; transactions come in Н5 (PR 3). */
export interface Snapshot {
  connected: Set<string>;
  connectors: ConnectorState[];
}

export interface ConnectorState {
  stationId: string;
  connectorId: number;
  status: string;
  errorCode: string;
  vendorErrorCode?: string;
  /** Station clock, as reported in StatusNotification. */
  statusTimestamp: string;
}

interface StatusRow extends RowDataPacket {
  stationId: string;
  connectorId: number;
  status: string;
  errorCode: string | null;
  vendorErrorCode: string | null;
  statusTimestamp: Date;
}

const TIMEOUT_MS = 10_000;
/** SteVe waits for the station's reply; 30 s per ADR-0005. */
const COMMAND_TIMEOUT_MS = 30_000;

/** Station answer, or `Failed` when the command never reached it. */
export interface OperationOutcome {
  status: 'Accepted' | 'Rejected' | 'Failed';
  reason?: string;
}

/** A transaction as SteVe stored it; stop fields set once StopTransaction arrived. */
export interface TxRow {
  transactionId: number;
  stationId: string;
  connectorId: number;
  idTag: string;
  startedAt: string;
  meterStartWh: number;
  stoppedAt?: string;
  meterStopWh?: number;
  stopReason?: string;
}

/** One MeterValues sample: all measurands that share a timestamp. */
export interface MeterSample {
  transactionId: number;
  sampledAt: string;
  energyWh?: number;
  powerW?: number;
  socPercent?: number;
}

interface TxDbRow extends RowDataPacket {
  transactionId: number;
  stationId: string;
  connectorId: number;
  idTag: string;
  startedAt: Date;
  startValue: string | null;
  stoppedAt: Date | null;
  stopValue: string | null;
  stopReason: string | null;
}

export interface MeterDbRow extends RowDataPacket {
  transactionId: number;
  sampledAt: Date;
  measurand: string | null;
  unit: string | null;
  value: string | null;
  phase: string | null;
}

/**
 * New (pk above the cursor), still open, or tracked-as-open transactions. The
 * `transaction` view joins the latest StopTransaction. Open ones are re-read
 * every poll: a start committed out of pk order or queued offline at the
 * station is still found.
 */
const TX_SQL = `
  SELECT t.transaction_pk AS transactionId, e.charge_box_id AS stationId, e.evse_id AS connectorId,
         t.id_tag AS idTag, COALESCE(t.start_timestamp, t.start_event_timestamp) AS startedAt,
         t.start_value AS startValue, t.stop_timestamp AS stoppedAt, t.stop_value AS stopValue,
         t.stop_reason AS stopReason
  FROM transaction t JOIN evse e ON e.evse_pk = t.evse_pk
  WHERE e.topology_source = 'ocpp1'
    AND (t.transaction_pk > ? OR t.stop_timestamp IS NULL OR t.transaction_pk IN (?))`;

/** Latest sample per transaction: values are absolute, older samples add nothing. */
const METER_SQL = `
  SELECT m.transaction_pk AS transactionId, m.value_timestamp AS sampledAt, m.measurand, m.unit, m.value, m.phase
  FROM connector_meter_value m
  JOIN (SELECT transaction_pk, MAX(value_timestamp) AS ts FROM connector_meter_value
        WHERE transaction_pk IN (?) GROUP BY transaction_pk) l
    ON l.transaction_pk = m.transaction_pk AND l.ts = m.value_timestamp`;

const wh = (v: string | null): number => Math.max(0, Math.round(Number(v) || 0));

const MEASURAND: Record<string, 'energyWh' | 'powerW' | 'socPercent'> = {
  'Energy.Active.Import.Register': 'energyWh',
  'Power.Active.Import': 'powerW',
  SoC: 'socPercent',
};

/** Phase totals only (phase NULL); kW/kWh scaled to W/Wh; OCPP default measurand is the energy register. */
export function toSamples(rows: MeterDbRow[]): MeterSample[] {
  const byTx = new Map<number, MeterSample>();
  for (const r of rows) {
    const sample = byTx.get(r.transactionId) ?? {
      transactionId: r.transactionId,
      sampledAt: r.sampledAt.toISOString(),
    };
    byTx.set(r.transactionId, sample);
    const field = MEASURAND[r.measurand ?? 'Energy.Active.Import.Register'];
    const v = r.phase ? NaN : Math.round(Number(r.value ?? NaN) * (r.unit === 'kWh' || r.unit === 'kW' ? 1000 : 1));
    if (field && v >= 0 && (field !== 'socPercent' || v <= 100)) sample[field] = v;
  }
  return [...byTx.values()];
}

/** SteVe REST answer for /operations/*: one entry per charge box. */
interface OperationResponse {
  successResponses?: { response: string }[];
  errorResponses?: unknown[];
  exceptions?: unknown[];
}

/**
 * Latest StatusNotification per connector (OCPP 1.6 topology: evse_id = connectorId).
 * From MariaDB, not REST: /statistics/status drops vendorErrorCode (SCU codes 600–971).
 * A snapshot, not a cursor: connector_status has no primary key and uses the station clock.
 */
const LATEST_STATUS_SQL = `
  SELECT e.charge_box_id AS stationId, e.evse_id AS connectorId, s.status,
         s.error_code AS errorCode, s.vendor_error_code AS vendorErrorCode, s.status_timestamp AS statusTimestamp
  FROM connector_status s
  JOIN evse e ON e.evse_pk = s.evse_pk
  JOIN (SELECT evse_pk, MAX(status_timestamp) AS ts FROM connector_status GROUP BY evse_pk) l
    ON l.evse_pk = s.evse_pk AND l.ts = s.status_timestamp
  WHERE e.topology_source = 'ocpp1'`;

/**
 * Stations whose socket is open but which have gone silent (half-open TCP, hung firmware):
 * no Heartbeat, StatusNotification or MeterValues for 2 × the Heartbeat interval SteVe hands
 * out in BootNotification, plus 30 s slack. Any message counts: after a SteVe restart the
 * station reconnects and sends statuses and samples, but its next Heartbeat may be a whole
 * interval away. Status and sample times come from the station clock (skew shifts the cutoff).
 * Never-heartbeated stations (NULL) count as fresh: they have just booted.
 */
const STALE_SQL = `
  SELECT c.charge_box_id AS stationId
  FROM charge_box c
  CROSS JOIN (SELECT UTC_TIMESTAMP() - INTERVAL (2 * heartbeat_interval_in_seconds + 30) SECOND AS cutoff
              FROM settings) s
  WHERE c.last_heartbeat_timestamp < s.cutoff
    AND NOT EXISTS (SELECT 1 FROM evse e JOIN connector_status cs ON cs.evse_pk = e.evse_pk
                    WHERE e.charge_box_id = c.charge_box_id AND cs.status_timestamp >= s.cutoff)
    AND NOT EXISTS (SELECT 1 FROM evse e JOIN connector_meter_value m ON m.evse_pk = e.evse_pk
                    WHERE e.charge_box_id = c.charge_box_id AND m.value_timestamp >= s.cutoff)`;

interface StaleRow extends RowDataPacket {
  stationId: string;
}

/** SteVe: REST API (`/steve/api/v1`, Basic Auth = WEBAPI user) + its MariaDB, read-only. */
export class SteveClient {
  private readonly config: Config;
  private readonly auth: string;
  private readonly db: Pool;

  constructor(config: Config) {
    this.config = config;
    this.auth = `Basic ${Buffer.from(`${config.steveApiUser}:${config.steveApiPassword}`).toString('base64')}`;
    // SteVe stores UTC (TZ=+00:00 in compose): read timestamps as UTC, not the host zone.
    this.db = createPool({ uri: config.steveDbUrl, timezone: 'Z', connectionLimit: 2, connectTimeout: TIMEOUT_MS });
  }

  async snapshot(): Promise<Snapshot> {
    const [connected, [rows], [stale]] = await Promise.all([
      this.get<{ connections: { chargeBoxId: string }[] }>('/statistics/connected'),
      this.db.query<StatusRow[]>(LATEST_STATUS_SQL),
      this.db.query<StaleRow[]>(STALE_SQL),
    ]);
    const hung = new Set(stale.map((r) => r.stationId));
    // Two notifications with the same timestamp tie in the join: keep one per connector.
    const latest = new Map(rows.map((r) => [`${r.stationId}:${r.connectorId}`, r]));
    return {
      connected: new Set(connected.connections.map((c) => c.chargeBoxId).filter((id) => !hung.has(id))),
      connectors: [...latest.values()].map((r) => ({
        stationId: r.stationId,
        connectorId: r.connectorId,
        status: r.status,
        errorCode: r.errorCode ?? 'NoError',
        ...(r.vendorErrorCode ? { vendorErrorCode: r.vendorErrorCode } : {}),
        statusTimestamp: r.statusTimestamp.toISOString(),
      })),
    };
  }

  async transactions(afterId: number, open: number[]): Promise<TxRow[]> {
    const [rows] = await this.db.query<TxDbRow[]>(TX_SQL, [afterId, open.length ? open : [-1]]);
    return rows.map((r) => ({
      transactionId: r.transactionId,
      stationId: r.stationId,
      connectorId: r.connectorId,
      idTag: r.idTag,
      startedAt: r.startedAt.toISOString(),
      meterStartWh: wh(r.startValue),
      ...(r.stoppedAt
        ? {
            stoppedAt: r.stoppedAt.toISOString(),
            meterStopWh: wh(r.stopValue),
            ...(r.stopReason ? { stopReason: r.stopReason } : {}),
          }
        : {}),
    }));
  }

  async meters(transactionIds: number[]): Promise<MeterSample[]> {
    if (!transactionIds.length) return [];
    const [rows] = await this.db.query<MeterDbRow[]>(METER_SQL, [transactionIds]);
    return toSamples(rows);
  }

  /**
   * Registers a tag for RemoteStart; 422 = exists already, fine. One
   * transaction at a time: maxActiveTransactionCount 0 would mean blocked.
   */
  async ensureTag(idTag: string): Promise<void> {
    const res = await this.post('/ocppTags', { idTag, maxActiveTransactionCount: 1 }, TIMEOUT_MS);
    if (res.status !== 201 && res.status !== 422) throw new Error(`SteVe /ocppTags: HTTP ${res.status}`);
  }

  /**
   * HTTP 400 = SteVe refused without asking the station: tag blocked, station
   * offline, transaction not active (ADR-0005). A timeout throws.
   */
  async operation(name: string, body: object): Promise<OperationOutcome> {
    const res = await this.post(`/operations/${name}`, body, COMMAND_TIMEOUT_MS);
    const json = (await res.json().catch(() => ({}))) as OperationResponse & { message?: string };
    if (res.status === 400) return { status: 'Failed', reason: json.message ?? 'refused by SteVe' };
    if (!res.ok) throw new Error(`SteVe /operations/${name}: HTTP ${res.status}`);
    const answer = json.successResponses?.[0]?.response;
    if (answer === 'Accepted' || answer === 'Rejected') return { status: answer };
    // UnlockConnector answers UnlockStatus instead.
    if (answer === 'Unlocked') return { status: 'Accepted' };
    if (answer === 'UnlockFailed' || answer === 'NotSupported') return { status: 'Rejected', reason: answer };
    return { status: 'Failed', reason: JSON.stringify([json.errorResponses, json.exceptions]).slice(0, 300) };
  }

  close(): Promise<void> {
    return this.db.end();
  }

  private post(path: string, body: object, timeoutMs: number): Promise<Response> {
    return fetch(`${this.config.steveApiUrl}${path}`, {
      method: 'POST',
      headers: { Authorization: this.auth, 'content-type': 'application/json' },
      body: JSON.stringify(body),
      signal: AbortSignal.timeout(timeoutMs),
    });
  }

  private async get<T>(path: string): Promise<T> {
    const res = await fetch(`${this.config.steveApiUrl}${path}`, {
      headers: { Authorization: this.auth },
      signal: AbortSignal.timeout(TIMEOUT_MS),
    });
    if (!res.ok) throw new Error(`SteVe ${path}: HTTP ${res.status}`);
    return (await res.json()) as T;
  }
}
