import { createPool, type Pool, type RowDataPacket } from 'mysql2/promise';
import type { Config } from './config.ts';

/** What the adapter needs from SteVe right now; transactions come in Н5. */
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

  close(): Promise<void> {
    return this.db.end();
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
