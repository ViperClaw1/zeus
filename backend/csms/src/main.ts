import { createServer } from 'node:http';
import { CSMS_ALIVE, STREAMS } from '@zeus/ocpp-contracts';
import { Redis } from 'ioredis';
import { loadConfig } from './config.ts';
import { apply, diff, type State } from './diff.ts';
import { SteveClient } from './steve.ts';

const KEY = { connected: 'csms:state:connected', connectors: 'csms:state:connectors' };
/** Bounded stream: the API consumes within seconds; ~1 day of events at pilot scale. */
const STREAM_MAXLEN = 100_000;

const config = loadConfig(process.env);
const redis = new Redis(config.redisUrl, { maxRetriesPerRequest: 2 });
const steve = new SteveClient(config);
const log = (msg: string) => process.stdout.write(`${new Date().toISOString()} csms ${msg}\n`);

async function loadState(): Promise<State> {
  const [connected, connectors] = await Promise.all([redis.smembers(KEY.connected), redis.hgetall(KEY.connectors)]);
  return { connected: new Set(connected), connectors: new Map(Object.entries(connectors)) };
}

/** Events and the new state are written in one MULTI: no lost or replayed events on crash. */
async function publish(prev: State, next: State, events: ReturnType<typeof diff>): Promise<void> {
  const tx = redis.multi();
  for (const e of events) tx.xadd(STREAMS.events, 'MAXLEN', '~', STREAM_MAXLEN, '*', 'event', JSON.stringify(e));
  for (const s of next.connected) if (!prev.connected.has(s)) tx.sadd(KEY.connected, s);
  for (const s of prev.connected) if (!next.connected.has(s)) tx.srem(KEY.connected, s);
  for (const [k, v] of next.connectors) if (prev.connectors.get(k) !== v) tx.hset(KEY.connectors, k, v);
  await tx.exec();
}

let state = await loadState();
let lastOkAt = 0;

async function tick(): Promise<void> {
  try {
    const events = diff(state, await steve.snapshot(), new Date());
    if (events.length) {
      const next = apply(state, events);
      await publish(state, next, events);
      state = next;
      for (const e of events)
        log(`${e.type} ${e.stationId}${e.type === 'ConnectorStatusChanged' ? `#${e.connectorId} ${e.status}` : ''}`);
    }
    lastOkAt = Date.now();
    await redis.set(CSMS_ALIVE.key, new Date(lastOkAt).toISOString(), 'EX', CSMS_ALIVE.ttlSec);
  } catch (e) {
    log(`poll failed: ${e instanceof Error ? e.message : String(e)}`);
  }
  setTimeout(() => void tick(), config.pollMs);
}

// Healthy while polls succeed: compose healthcheck and the "CSMS down" alert.
createServer((req, res) => {
  const ok = req.url === '/health' && Date.now() - lastOkAt < config.pollMs * 5;
  res
    .writeHead(ok ? 200 : 503, { 'content-type': 'application/json' })
    .end(JSON.stringify({ status: ok ? 'ok' : 'down' }));
}).listen(config.healthPort);

log(`polling ${config.steveApiUrl} every ${config.pollMs} ms → ${STREAMS.events}`);
void tick();

for (const signal of ['SIGINT', 'SIGTERM'] as const) {
  process.on(signal, () => void Promise.allSettled([redis.quit(), steve.close()]).finally(() => process.exit(0)));
}
