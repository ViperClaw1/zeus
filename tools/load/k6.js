// Basic load test (plan Н14): REST reads, 200 WebSocket clients, charging on tools/ocpp-sim stations.
// Run by hand against staging (OTP_TEST_MODE=true): docs/runbooks/load-test.md.
//
//   docker run --rm -i -e BASE=https://staging.zeus-energy.kz/api grafana/k6 run - < tools/load/k6.js
//
// Env: BASE (no trailing /), USERS (logged-in pool, default 20), CHARGERS (sessions in parallel,
// default 10 — one per LOAD-n station), RPS (REST, default 50), DURATION (default 5m), WS (default 200),
// PHONE_PREFIX (default +7700880; users are PHONE_PREFIX + 4 digits).
import { check, fail, sleep } from 'k6';
import http from 'k6/http';
import { Counter } from 'k6/metrics';
import ws from 'k6/ws';

const BASE = __ENV.BASE || 'http://localhost:3000';
const API = `${BASE}/v1`;
const USERS = Number(__ENV.USERS || 20);
const CHARGERS = Number(__ENV.CHARGERS || 10);
const RPS = Number(__ENV.RPS || 50);
const DURATION = __ENV.DURATION || '5m';
const WS = Number(__ENV.WS || 200);
const PREFIX = __ENV.PHONE_PREFIX || '+7700880';
const HOLD_MS = 60_000;

const wsMessages = new Counter('ws_messages');
const sessionsCompleted = new Counter('sessions_completed');

export const options = {
  // /auth is limited to 30 requests per minute per IP (two per login): setup paces itself.
  setupTimeout: `${Math.ceil(USERS * 2.2) + 30}s`,
  scenarios: Object.fromEntries(Object.entries(scenarios()).filter(([, s]) => s.vus !== 0)),
  thresholds: {
    'http_req_duration{scenario:rest}': ['p(95)<300'],
    'http_req_failed{scenario:rest}': ['rate<0.01'],
    checks: ['rate>0.99'],
    ...(CHARGERS ? { sessions_completed: [`count>=${CHARGERS}`] } : {}),
  },
};

/** CHARGERS=0 or WS=0 leaves that scenario out (k6 refuses 0 VUs). */
function scenarios() {
  return {
    rest: {
      executor: 'constant-arrival-rate',
      exec: 'rest',
      rate: RPS,
      timeUnit: '1s',
      duration: DURATION,
      preAllocatedVUs: 50,
      maxVUs: 200,
    },
    realtime: { executor: 'per-vu-iterations', exec: 'realtime', vus: WS, iterations: 1, maxDuration: DURATION },
    charging: {
      executor: 'per-vu-iterations',
      exec: 'charging',
      vus: CHARGERS,
      iterations: 1,
      maxDuration: DURATION,
      startTime: '10s',
    },
  };
}

const json = (token) => ({
  headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
});
const phone = (i) => `${PREFIX}${String(i).padStart(4, '0')}`;

/** Logs the pool in with the test code; returns access tokens (valid 15 min — keep DURATION below that). */
export function setup() {
  const tokens = [];
  for (let i = 0; i < USERS; i++) {
    const body = JSON.stringify({ phone: phone(i) });
    const sent = http.post(`${API}/auth/otp`, body, json(''));
    // 429 otp_resend_too_early: a code from a run < 60 s ago is still valid.
    if (sent.status !== 204 && sent.status !== 429) fail(`otp ${phone(i)}: ${sent.status} ${sent.body}`);
    const r = http.post(`${API}/auth/verify`, JSON.stringify({ phone: phone(i), code: '000000' }), json(''));
    if (r.status !== 200) fail(`verify ${phone(i)}: ${r.status} ${r.body}`);
    tokens.push(r.json('accessToken'));
    sleep(2.1);
  }
  const stations = http.get(`${API}/stations`, json(tokens[0])).json();
  const n = (s) => Number(s.name.slice('LOAD-'.length));
  const load = stations.filter((s) => /^LOAD-\d+$/.test(s.name)).sort((a, b) => n(a) - n(b));
  if (load.length < CHARGERS) fail(`need ${CHARGERS} stations named LOAD-1..LOAD-${CHARGERS}, found ${load.length}`);
  return { tokens, connectors: load.slice(0, CHARGERS).map((s) => s.connectors[0].id) };
}

/** What the map and the wallet screen read. */
export function rest(data) {
  const token = data.tokens[(__VU + __ITER) % data.tokens.length];
  const r = __ITER % 2 ? http.get(`${API}/wallet`, json(token)) : http.get(`${API}/stations`, json(token));
  check(r, { 'rest 200': (res) => res.status === 200 });
}

/** One map screen: auth, then station events until the test ends. */
export function realtime(data) {
  const token = data.tokens[__VU % data.tokens.length];
  const res = ws.connect(`${API.replace(/^http/, 'ws')}/ws/stations`, {}, (socket) => {
    socket.on('open', () => socket.send(JSON.stringify({ type: 'auth', token })));
    socket.on('message', () => wsMessages.add(1));
    // 4401 bad token, 4403 channel refused (RealtimeService); ours is 1000.
    socket.on('close', (code) => check(code, { 'ws not refused': (c) => !(c >= 4000) }));
    socket.setTimeout(() => socket.close(1000), Math.max(10_000, parseDuration(DURATION) - 20_000));
  });
  check(res, { 'ws 101': (r) => r && r.status === 101 });
}

/** Start → charging → hold 60 s → stop → completed. The first CHARGERS users need money (grant.cli). */
export function charging(data) {
  const i = __VU - 1;
  const opts = json(data.tokens[i]);
  opts.headers['idempotency-key'] = uuid();
  const start = http.post(`${API}/sessions`, JSON.stringify({ connectorId: data.connectors[i] }), opts);
  if (!check(start, { 'session 201': (r) => r.status === 201 })) return console.error(`start: ${start.body}`);
  const id = start.json('id');
  if (!waitFor(id, opts, 'charging', 70)) return;
  sleep(HOLD_MS / 1000);
  check(http.post(`${API}/sessions/${id}/stop`, null, opts), { 'stop 202': (r) => r.status === 202 });
  if (waitFor(id, opts, 'completed', 60)) sessionsCompleted.add(1);
}

function waitFor(id, opts, status, sec) {
  let last = '';
  for (let t = 0; t < sec; t++) {
    last = http.get(`${API}/sessions/${id}`, opts).json('status');
    if (last === status) return true;
    if (last === 'failed') break;
    sleep(1);
  }
  check(last, { [`session ${status}`]: (s) => s === status });
  return false;
}

function parseDuration(d) {
  const m = /^(\d+)(ms|s|m|h)$/.exec(d);
  if (!m) return 300_000;
  return Number(m[1]) * { ms: 1, s: 1000, m: 60_000, h: 3_600_000 }[m[2]];
}

function uuid() {
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = (Math.random() * 16) | 0;
    return (c === 'x' ? r : (r & 0x3) | 0x8).toString(16);
  });
}
