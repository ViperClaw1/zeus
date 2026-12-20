import { createServer } from 'node:http';
import { CSMS_ALIVE, OcppCommand, STREAMS } from '@zeus/ocpp-contracts';
import { Redis } from 'ioredis';
import { execute, refreshStatuses } from './commands.ts';
import { loadConfig } from './config.ts';
import { initSentry, report } from './sentry.ts';
import { apply, diff, forget, type State } from './diff.ts';
import { SteveClient } from './steve.ts';
import { applyTransactions, diffTransactions, meterIds, type OpenTx, type TxState } from './transactions.ts';

const KEY = {
  connected: 'csms:state:connected',
  connectors: 'csms:state:connectors',
  /** transactionId → JSON of TxState.open entry */
  tx: 'csms:state:tx',
  txMaxId: 'csms:state:tx-max-id',
  /** Stations to publish again (`ResendState`), until the poll that did it. */
  resend: 'csms:state:resend',
};
/** Bounded stream: the API consumes within seconds; ~1 day of events at pilot scale. */
const STREAM_MAXLEN = 100_000;

initSentry(process.env); // no SENTRY_DSN → off
const config = loadConfig(process.env);
const redis = new Redis(config.redisUrl, { maxRetriesPerRequest: 2 });
const steve = new SteveClient(config);
const log = (msg: string) => process.stdout.write(`${new Date().toISOString()} csms ${msg}\n`);

async function loadState(): Promise<State> {
  const [connected, connectors] = await Promise.all([redis.smembers(KEY.connected), redis.hgetall(KEY.connectors)]);
  return { connected: new Set(connected), connectors: new Map(Object.entries(connectors)) };
}

/** Empty on the first run: history replays once, the API dedupes by session state. */
async function loadTxState(): Promise<TxState> {
  const [open, maxId] = await Promise.all([redis.hgetall(KEY.tx), redis.get(KEY.txMaxId)]);
  return {
    maxId: Number(maxId ?? 0),
    open: new Map(Object.entries(open).map(([k, v]) => [Number(k), JSON.parse(v) as OpenTx])),
  };
}

/** Events and the new state are written in one MULTI: no lost or replayed events on crash. */
async function publish(
  prev: State,
  next: State,
  nextTx: TxState,
  events: ReturnType<typeof diff>,
  resent: string[],
): Promise<void> {
  const tx = redis.multi();
  if (resent.length) tx.srem(KEY.resend, ...resent);
  for (const e of events) tx.xadd(STREAMS.events, 'MAXLEN', '~', STREAM_MAXLEN, '*', 'event', JSON.stringify(e));
  for (const s of next.connected) if (!prev.connected.has(s)) tx.sadd(KEY.connected, s);
  for (const s of prev.connected) if (!next.connected.has(s)) tx.srem(KEY.connected, s);
  for (const [k, v] of next.connectors) if (prev.connectors.get(k) !== v) tx.hset(KEY.connectors, k, v);
  // The open set is a handful of rows: rewrite it whole.
  tx.del(KEY.tx).set(KEY.txMaxId, String(nextTx.maxId));
  for (const [k, v] of nextTx.open) tx.hset(KEY.tx, String(k), JSON.stringify(v));
  await tx.exec();
}

let state = await loadState();
let txState = await loadTxState();
let lastOkAt = 0;
/** For /metrics: failures since start, and command results by type and status. */
const errors = { poll: 0, command: 0 };
const results = new Map<string, number>();

function describe(e: ReturnType<typeof diff>[number]): string {
  if (e.type === 'ConnectorStatusChanged') return `${e.type} ${e.stationId}#${e.connectorId} ${e.status}`;
  if (e.type === 'StationConnected' || e.type === 'StationDisconnected') return `${e.type} ${e.stationId}`;
  return `${e.type} ${e.stationId} tx ${e.transactionId}`;
}

async function tick(): Promise<void> {
  try {
    // Read before the snapshot: a request that comes later waits for the next poll.
    const resend = await redis.smembers(KEY.resend);
    const [snapshot, rows] = await Promise.all([
      steve.snapshot(),
      steve.transactions(txState.maxId, [...txState.open.keys()]),
    ]);
    const prev = forget(state, resend, snapshot);
    const samples = await steve.meters(meterIds(txState, rows));
    // Transactions first: SteVe stores StartTransaction before the Charging status, so the stream keeps the station's order.
    const events = [...diffTransactions(txState, rows, samples), ...diff(prev, snapshot, new Date())];
    if (events.length || resend.length) {
      const next = apply(prev, events);
      const nextTx = applyTransactions(txState, events);
      await publish(state, next, nextTx, events, resend);
      state = next;
      txState = nextTx;
      for (const e of events) log(describe(e));
      void refreshStatuses(steve, events, log); // not awaited: SteVe waits up to 30 s for the station
    }
    lastOkAt = Date.now();
    await redis.set(CSMS_ALIVE.key, new Date(lastOkAt).toISOString(), 'EX', CSMS_ALIVE.ttlSec);
  } catch (e) {
    log(`poll failed: ${e instanceof Error ? e.message : String(e)}`);
    errors.poll++;
    report(e);
  }
  setTimeout(() => void tick(), config.pollMs);
}

/**
 * `ocpp.commands` (field `command`) → SteVe → `ocpp.command-results` (field
 * `result`), group `csms`. Result and XACK in one MULTI. A new group starts at
 * `$`: commands sent while no adapter existed are stale anyway. One fixed
 * consumer name: after a crash the restarted adapter re-reads its own pending
 * entries; a replayed RemoteStart is rejected by the busy connector or expires.
 */
const GROUP = 'csms';
const CONSUMER = 'csms';
const commandsConn = redis.duplicate();
let stopping = false;

const createGroup = () =>
  commandsConn.xgroup('CREATE', STREAMS.commands, GROUP, '$', 'MKSTREAM').catch((e: unknown) => {
    if (!String(e).includes('BUSYGROUP')) throw e;
  });

async function handleCommand(id: string, raw: string): Promise<void> {
  let parsed;
  try {
    parsed = OcppCommand.safeParse(JSON.parse(raw));
  } catch {
    // not JSON
  }
  const tx = redis.multi();
  const cmd = parsed?.success ? parsed.data : null;
  if (cmd?.type === 'ResendState') {
    tx.sadd(KEY.resend, cmd.stationId);
    log(`${cmd.type} ${cmd.stationId}`);
  } else if (cmd) {
    const result = await execute(steve, cmd, () => new Date());
    tx.xadd(STREAMS.commandResults, 'MAXLEN', '~', STREAM_MAXLEN, '*', 'result', JSON.stringify(result));
    const key = `type="${result.type}",status="${result.status}"`;
    results.set(key, (results.get(key) ?? 0) + 1);
    log(`${result.type} ${result.stationId} → ${result.status}${result.reason ? ` (${result.reason})` : ''}`);
  } else log(`skipped command: ${raw.slice(0, 200)}`); // retrying cannot fix it
  await tx.xack(STREAMS.commands, GROUP, id).exec();
}

async function consumeCommands(): Promise<void> {
  await createGroup();
  let cursor = '0'; // own pending entries first, then new ones
  while (!stopping) {
    try {
      const res = (await commandsConn.xreadgroup(
        'GROUP',
        GROUP,
        CONSUMER,
        'COUNT',
        10,
        'BLOCK',
        5000,
        'STREAMS',
        STREAMS.commands,
        cursor,
      )) as [string, [string, string[]][]][] | null;
      const entries = res?.[0]?.[1] ?? [];
      if (cursor === '0' && entries.length === 0) cursor = '>';
      // ponytail: a batch waits for its slowest station (≤ 30 s); per-station queues if that ever hurts.
      await Promise.all(entries.map(([id, fields]) => handleCommand(id, fields[1] ?? '')));
    } catch (e) {
      if (stopping) return;
      if (String(e).includes('NOGROUP')) {
        await createGroup().catch(() => undefined);
        cursor = '0';
        continue;
      }
      log(`commands failed: ${e instanceof Error ? e.message : String(e)}`);
      errors.command++;
      report(e);
      await new Promise((r) => setTimeout(r, 1000));
    }
  }
}

// /health: compose healthcheck. /metrics: Prometheus (infra/monitoring), inside the compose network only.
createServer((req, res) => {
  if (req.url === '/metrics')
    return void res.writeHead(200, { 'content-type': 'text/plain; version=0.0.4' }).end(metrics());
  const ok = req.url === '/health' && Date.now() - lastOkAt < config.pollMs * 5;
  res
    .writeHead(ok ? 200 : 503, { 'content-type': 'application/json' })
    .end(JSON.stringify({ status: ok ? 'ok' : 'down' }));
}).listen(config.healthPort);

log(`polling ${config.steveApiUrl} every ${config.pollMs} ms → ${STREAMS.events}`);
void tick();
void consumeCommands();

for (const signal of ['SIGINT', 'SIGTERM'] as const) {
  process.on(signal, () => {
    stopping = true;
    commandsConn.disconnect();
    void Promise.allSettled([redis.quit(), steve.close()]).finally(() => process.exit(0));
  });
}

function metrics(): string {
  const counter = (name: string, help: string, lines: string[]) =>
    `# HELP ${name} ${help}\n# TYPE ${name} counter\n${lines.map((l) => `${name}${l}\n`).join('')}`;
  return [
    `# HELP zeus_csms_last_poll_ok_seconds Unix time of the last successful SteVe poll.\n# TYPE zeus_csms_last_poll_ok_seconds gauge\nzeus_csms_last_poll_ok_seconds ${Math.floor(lastOkAt / 1000)}\n`,
    counter('zeus_csms_errors_total', 'Failed SteVe polls and command reads.', [
      `{kind="poll"} ${errors.poll}`,
      `{kind="command"} ${errors.command}`,
    ]),
    counter(
      'zeus_ocpp_command_results_total',
      'OCPP command results by type and status.',
      [...results].map(([k, v]) => `{${k}} ${v}`),
    ),
  ].join('');
}
