/**
 * End-to-end on the CI stack (infra/compose/ci.yml): virtual station → SteVe → CSMS adapter → ocpp.events.
 * Run: COMPOSE_PROFILES=csms docker compose -f infra/compose/ci.yml up -d --build --wait
 *      pnpm --filter ocpp-sim run scenarios
 */
import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';
import { OcppEvent, STREAMS } from '@zeus/ocpp-contracts';
import { Redis } from 'ioredis';
import { VirtualStation } from '../src/station.ts';

const env = (name: string, fallback: string) => process.env[name] ?? fallback;
const STEVE_WS = env('STEVE_WS_URL', 'ws://localhost:8180/steve/websocket/CentralSystemService');
const STEVE_API = env('STEVE_API_URL', 'http://localhost:8180/steve/api/v1');
const AUTH = `Basic ${Buffer.from(`${env('STEVE_API_USER', 'admin')}:${env('STEVE_API_PASSWORD', 'zeus-api')}`).toString('base64')}`;

const redis = new Redis(env('REDIS_URL', 'redis://localhost:6379'));
const stationId = `SIM-${Date.now().toString(36)}`;
const ID_TAG = stationId; // fresh tag per run; SteVe: maxActiveTransactionCount 0 = blocked
let station: VirtualStation;
let cursor = '0-0';

async function steve<T>(path: string, body?: object): Promise<T> {
  const res = await fetch(`${STEVE_API}${path}`, {
    method: body ? 'POST' : 'GET',
    headers: { Authorization: AUTH, 'content-type': 'application/json' },
    ...(body ? { body: JSON.stringify(body) } : {}),
  });
  assert.ok(res.ok, `SteVe ${path}: HTTP ${res.status}`);
  return (await res.json()) as T;
}

/** Next event of this station matching `match`, reading the stream forward from the last hit. */
async function expectEvent(match: (e: OcppEvent) => boolean, timeoutMs = 20_000): Promise<OcppEvent> {
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    const res = await redis.xread('COUNT', 100, 'BLOCK', 1000, 'STREAMS', STREAMS.events, cursor);
    for (const [id, fields] of res?.[0]?.[1] ?? []) {
      cursor = id;
      const event = OcppEvent.parse(JSON.parse(fields[1] ?? '{}'));
      if (event.stationId === stationId && match(event)) return event;
    }
  }
  throw new Error(`no matching event for ${stationId} within ${timeoutMs} ms`);
}

const status = (connectorId: number, s: string) => (e: OcppEvent) =>
  e.type === 'ConnectorStatusChanged' && e.connectorId === connectorId && e.status === s;

describe(`charging on SteVe (${stationId})`, () => {
  before(async () => {
    const last = await redis.xrevrange(STREAMS.events, '+', '-', 'COUNT', 1);
    cursor = last[0]?.[0] ?? '0-0';
    await steve('/ocppTags', { idTag: ID_TAG, maxActiveTransactionCount: 1 });
    station = new VirtualStation({
      url: `${STEVE_WS}/${stationId}`,
      connectors: 2,
      powerKw: 160,
      meterIntervalSec: 2,
      log: () => undefined,
    });
  });

  after(async () => {
    station.shutdown();
    await redis.quit();
  });

  it('boot → StationConnected and Available on both connectors', async () => {
    await station.boot();
    await expectEvent((e) => e.type === 'StationConnected');
    // Order between connectors is not guaranteed (SteVe returns them in its own order).
    const pending = new Set([1, 2]);
    while (pending.size) {
      const e = await expectEvent((ev) => [...pending].some((c) => status(c, 'Available')(ev)));
      if (e.type === 'ConnectorStatusChanged') pending.delete(e.connectorId);
    }
  });

  it('RemoteStart → Charging', async () => {
    const res = await steve<{ successResponses: { response: string }[] }>('/operations/RemoteStartTransaction', {
      chargeBoxIdList: [stationId],
      connectorId: 1,
      idTag: ID_TAG,
    });
    assert.equal(res.successResponses[0]?.response, 'Accepted');
    await expectEvent(status(1, 'Charging'));
  });

  it('network drop mid-transaction → Disconnected, then Connected; transaction survives', async () => {
    const drop = station.dropFor(8);
    await expectEvent((e) => e.type === 'StationDisconnected');
    await drop;
    await expectEvent((e) => e.type === 'StationConnected');
    assert.equal(station.activeTransactions.length, 1);
  });

  it('RemoteStop → Available; SteVe has the transaction with energy', async () => {
    const [transactionId] = station.activeTransactions;
    await steve('/operations/RemoteStopTransaction', { chargeBoxIdList: [stationId], transactionId });
    await expectEvent(status(1, 'Available'));
    const [tx] = await steve<{ startValue: string; stopValue: string; stopReason: string }[]>(
      `/transactions?chargeBoxId=${stationId}&type=ALL`,
    );
    assert.equal(tx?.stopReason, 'Remote');
    assert.ok(Number(tx.stopValue) > Number(tx.startValue), 'energy was metered');
  });
});
