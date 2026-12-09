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

interface StatusRow {
  chargeBoxId: string;
  connectorId: number;
  status: string;
  errorCode: string;
  vendorErrorCode?: string | null;
  statusTimestamp: string;
}

const TIMEOUT_MS = 10_000;

/** SteVe REST API (`/steve/api/v1`, Basic Auth = WEBAPI user). */
export class SteveClient {
  private readonly config: Config;
  private readonly auth: string;

  constructor(config: Config) {
    this.config = config;
    this.auth = `Basic ${Buffer.from(`${config.steveApiUser}:${config.steveApiPassword}`).toString('base64')}`;
  }

  async snapshot(): Promise<Snapshot> {
    const [connected, status] = await Promise.all([
      this.get<{ connections: { chargeBoxId: string }[] }>('/statistics/connected'),
      // AsReported: keep connectorId 0 (station-level status) as the station sent it.
      this.get<{ connectors: StatusRow[] }>('/statistics/status?connectorZeroStrategy=AsReported'),
    ]);
    return {
      connected: new Set(connected.connections.map((c) => c.chargeBoxId)),
      connectors: status.connectors.map((r) => ({
        stationId: r.chargeBoxId,
        connectorId: r.connectorId,
        status: r.status,
        errorCode: r.errorCode,
        ...(r.vendorErrorCode ? { vendorErrorCode: r.vendorErrorCode } : {}),
        statusTimestamp: r.statusTimestamp,
      })),
    };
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
