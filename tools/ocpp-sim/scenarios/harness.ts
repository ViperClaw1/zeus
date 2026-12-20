/**
 * Shared setup for end-to-end scenarios on the CI stack (infra/compose/ci.yml):
 * virtual station → SteVe → CSMS adapter → ocpp.events.
 * Run: COMPOSE_PROFILES=csms docker compose -f infra/compose/ci.yml up -d --build --wait
 *      pnpm --filter ocpp-sim run scenarios
 */
import assert from 'node:assert/strict';
import { CommandResult, type OcppCommand, OcppEvent, STREAMS } from '@zeus/ocpp-contracts';
import { Redis } from 'ioredis';
import { VirtualStation } from '../src/station.ts';

const env = (name: string, fallback: string) => process.env[name] ?? fallback;
const STEVE_WS = env('STEVE_WS_URL', 'ws://localhost:8180/steve/websocket/CentralSystemService');
const STEVE_API = env('STEVE_API_URL', 'http://localhost:8180/steve/api/v1');
const AUTH = `Basic ${Buffer.from(`${env('STEVE_API_USER', 'admin')}:${env('STEVE_API_PASSWORD', 'zeus-api')}`).toString('base64')}`;

/** SteVe REST answer for /operations/*: one entry per charge box. */
export interface OperationResult {
  successResponses: { chargeBoxId: string; response: string }[];
  errorResponses: unknown[];
  exceptions: unknown[];
}

export const status = (connectorId: number, s: string) => (e: OcppEvent) =>
  e.type === 'ConnectorStatusChanged' && e.connectorId === connectorId && e.status === s;

/** One virtual station with a fresh id, plus helpers to drive SteVe and read ocpp.events. */
export class Scenario {
  readonly stationId: string;
  readonly station: VirtualStation;
  // Lazy: a skipped scenario never connects, so its process can exit.
  private readonly redis = new Redis(env('REDIS_URL', 'redis://localhost:6379'), { lazyConnect: true });
  private cursor = '0-0';

  constructor(prefix: string, opts: { statusOnReconnect?: boolean } = {}) {
    this.stationId = `${prefix}-${Date.now().toString(36)}`;
    this.station = new VirtualStation({
      url: `${STEVE_WS}/${this.stationId}`,
      connectors: 2,
      powerKw: 160,
      meterIntervalSec: 2,
      log: () => undefined,
      ...opts,
    });
  }

  /** Remember the stream position, then boot and wait until both connectors are Available. */
  async boot(): Promise<void> {
    const last = await this.redis.xrevrange(STREAMS.events, '+', '-', 'COUNT', 1);
    this.cursor = last[0]?.[0] ?? '0-0';
    await this.station.boot();
    await this.expectEvent((e) => e.type === 'StationConnected');
    // Order between connectors is not guaranteed (SteVe returns them in its own order).
    const pending = new Set([1, 2]);
    while (pending.size) {
      const e = await this.expectEvent((ev) => [...pending].some((c) => status(c, 'Available')(ev)));
      if (e.type === 'ConnectorStatusChanged') pending.delete(e.connectorId);
    }
  }

  async close(): Promise<void> {
    this.station.shutdown();
    await this.redis.quit();
  }

  async steve<T>(path: string, body?: object): Promise<T> {
    const res = await fetch(`${STEVE_API}${path}`, {
      method: body ? 'POST' : 'GET',
      headers: { Authorization: AUTH, 'content-type': 'application/json' },
      ...(body ? { body: JSON.stringify(body) } : {}),
    });
    assert.ok(res.ok, `SteVe ${path}: HTTP ${res.status} ${await res.clone().text()}`);
    return (await res.json()) as T;
  }

  /** A command SteVe must refuse itself (HTTP 400) before anything reaches the station. */
  async steveRefuses(path: string, body: object): Promise<string> {
    const res = await fetch(`${STEVE_API}${path}`, {
      method: 'POST',
      headers: { Authorization: AUTH, 'content-type': 'application/json' },
      body: JSON.stringify(body),
    });
    assert.equal(res.status, 400, `SteVe ${path}: expected 400, got ${res.status}`);
    return ((await res.json()) as { message: string }).message;
  }

  /** idTag in SteVe. maxActiveTransactionCount 0 = blocked (SteVe semantics). */
  async createTag(idTag: string, maxActiveTransactionCount = 1): Promise<void> {
    await this.steve('/ocppTags', { idTag, maxActiveTransactionCount });
  }

  remoteStart(connectorId: number, idTag: string): Promise<OperationResult> {
    return this.steve('/operations/RemoteStartTransaction', { chargeBoxIdList: [this.stationId], connectorId, idTag });
  }

  remoteStop(transactionId: number): Promise<OperationResult> {
    return this.steve('/operations/RemoteStopTransaction', { chargeBoxIdList: [this.stationId], transactionId });
  }

  transactions(): Promise<{ id: number; startValue: string; stopValue: string | null; stopReason: string | null }[]> {
    return this.steve(`/transactions?chargeBoxId=${this.stationId}&type=ALL`);
  }

  /** The API saved this station: the adapter must publish its state again. No result comes. */
  async resendState(): Promise<void> {
    const command = {
      type: 'ResendState',
      stationId: this.stationId,
      correlationId: crypto.randomUUID(),
      issuedAt: new Date().toISOString(),
    };
    await this.redis.xadd(STREAMS.commands, '*', 'command', JSON.stringify(command));
  }

  /** Publish a command the way the API will, then wait for the adapter's answer. */
  /** `cmd` without stationId/correlationId; the adapter validates the rest (OcppCommand). */
  async command(
    cmd: { type: OcppCommand['type']; issuedAt?: string } & Record<string, unknown>,
  ): Promise<CommandResult> {
    const correlationId = crypto.randomUUID();
    const full = { issuedAt: new Date().toISOString(), ...cmd, correlationId, stationId: this.stationId };
    const last = await this.redis.xrevrange(STREAMS.commandResults, '+', '-', 'COUNT', 1);
    let cursor = last[0]?.[0] ?? '0-0';
    await this.redis.xadd(STREAMS.commands, '*', 'command', JSON.stringify(full));
    const deadline = Date.now() + 40_000; // SteVe's own 30 s + slack
    while (Date.now() < deadline) {
      const res = await this.redis.xread('COUNT', 100, 'BLOCK', 1000, 'STREAMS', STREAMS.commandResults, cursor);
      for (const [id, fields] of res?.[0]?.[1] ?? []) {
        cursor = id;
        const result = CommandResult.parse(JSON.parse(fields[1] ?? '{}'));
        if (result.correlationId === correlationId) return result;
      }
    }
    throw new Error(`no result for ${cmd.type} within 40 s`);
  }

  /** Next event of this station matching `match`, reading the stream forward from the last hit. */
  async expectEvent(match: (e: OcppEvent) => boolean, timeoutMs = 20_000): Promise<OcppEvent> {
    const deadline = Date.now() + timeoutMs;
    while (Date.now() < deadline) {
      const res = await this.redis.xread('COUNT', 100, 'BLOCK', 1000, 'STREAMS', STREAMS.events, this.cursor);
      for (const [id, fields] of res?.[0]?.[1] ?? []) {
        this.cursor = id;
        const event = OcppEvent.parse(JSON.parse(fields[1] ?? '{}'));
        if (event.stationId === this.stationId && match(event)) return event;
      }
    }
    throw new Error(`no matching event for ${this.stationId} within ${timeoutMs} ms`);
  }
}
