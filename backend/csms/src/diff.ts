import { createHash } from 'node:crypto';
import { ConnectorStatus, type OcppEvent } from '@zeus/ocpp-contracts';
import type { Snapshot } from './steve.ts';

/** Last published state, kept in Redis so a restart does not replay everything. */
export interface State {
  connected: Set<string>;
  /** `${stationId}:${connectorId}` → `${status}|${errorCode}|${vendorErrorCode}` */
  connectors: Map<string, string>;
}

const id = (...parts: (string | number)[]) => createHash('sha256').update(parts.join('|')).digest('hex').slice(0, 32);

/**
 * Pure: snapshot vs last published state → events to publish, in order:
 * connects, connector changes, disconnects. Event ids are deterministic.
 */
export function diff(prev: State, next: Snapshot, now: Date): OcppEvent[] {
  const at = now.toISOString();
  const events: OcppEvent[] = [];

  for (const stationId of next.connected) {
    if (!prev.connected.has(stationId)) {
      events.push({ type: 'StationConnected', eventId: id('conn', stationId, at), stationId, occurredAt: at });
    }
  }

  for (const c of next.connectors) {
    const status = ConnectorStatus.safeParse(c.status);
    if (!status.success) continue; // not OCPP 1.6 — never forward garbage to the API
    const value = `${c.status}|${c.errorCode}|${c.vendorErrorCode ?? ''}`;
    if (prev.connectors.get(`${c.stationId}:${c.connectorId}`) === value) continue;
    events.push({
      type: 'ConnectorStatusChanged',
      eventId: id('status', c.stationId, c.connectorId, c.statusTimestamp, value),
      stationId: c.stationId,
      occurredAt: new Date(c.statusTimestamp).toISOString(),
      connectorId: c.connectorId,
      status: status.data,
      errorCode: c.errorCode,
      ...(c.vendorErrorCode ? { vendorErrorCode: c.vendorErrorCode } : {}),
    });
  }

  for (const stationId of prev.connected) {
    if (!next.connected.has(stationId)) {
      events.push({ type: 'StationDisconnected', eventId: id('disc', stationId, at), stationId, occurredAt: at });
    }
  }
  return events;
}

/**
 * As if `stations` were never published: `diff` with `next` sends their link and statuses again.
 * A link lost since the last poll is kept, or `diff` would not say «disconnected».
 */
export function forget(state: State, stations: string[], next: Snapshot): State {
  const gone = new Set(stations);
  return {
    connected: new Set([...state.connected].filter((s) => !gone.has(s) || !next.connected.has(s))),
    connectors: new Map([...state.connectors].filter(([key]) => !gone.has(key.slice(0, key.lastIndexOf(':'))))),
  };
}

/** State after `events` were published. */
export function apply(prev: State, events: OcppEvent[]): State {
  const state: State = { connected: new Set(prev.connected), connectors: new Map(prev.connectors) };
  for (const e of events) {
    if (e.type === 'StationConnected') state.connected.add(e.stationId);
    else if (e.type === 'StationDisconnected') state.connected.delete(e.stationId);
    else if (e.type === 'ConnectorStatusChanged')
      state.connectors.set(`${e.stationId}:${e.connectorId}`, `${e.status}|${e.errorCode}|${e.vendorErrorCode ?? ''}`);
  }
  return state;
}
