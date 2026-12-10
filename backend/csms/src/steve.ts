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
    const [connected, [rows]] = await Promise.all([
      this.get<{ connections: { chargeBoxId: string }[] }>('/statistics/connected'),
      this.db.query<StatusRow[]>(LATEST_STATUS_SQL),
    ]);
    // Two notifications with the same timestamp tie in the join: keep one per connector.
    const latest = new Map(rows.map((r) => [`${r.stationId}:${r.connectorId}`, r]));
    return {
      connected: new Set(connected.connections.map((c) => c.chargeBoxId)),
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
