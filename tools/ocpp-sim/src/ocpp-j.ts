import { randomUUID } from 'node:crypto';
import WebSocket from 'ws';

/** OCPP-J framing (OCPP 1.6 JSON, §4): CALL=2, CALLRESULT=3, CALLERROR=4. */
type Payload = Record<string, unknown>;
type Frame = [2, string, string, Payload] | [3, string, Payload] | [4, string, string, string, Payload];

export type CallHandler = (action: string, payload: Payload) => Promise<Payload> | Payload;

export class OcppError extends Error {
  readonly code: string;
  constructor(code: string, message = code) {
    super(message);
    this.code = code;
  }
}

const CALL_TIMEOUT_MS = 30_000;

/** One WebSocket connection to the CSMS with request/response matching. */
export class OcppConnection {
  private readonly ws: WebSocket;
  private readonly pending = new Map<string, { resolve: (p: Payload) => void; reject: (e: Error) => void }>();
  private readonly log: (line: string) => void;
  private readonly onCall: CallHandler;

  constructor(url: string, opts: { password?: string; log: (line: string) => void; onCall: CallHandler }) {
    this.log = opts.log;
    this.onCall = opts.onCall;
    const headers: Record<string, string> = {};
    if (opts.password) {
      const id = decodeURIComponent(url.split('/').pop() ?? '');
      headers['Authorization'] = `Basic ${Buffer.from(`${id}:${opts.password}`).toString('base64')}`;
    }
    this.ws = new WebSocket(url, ['ocpp1.6'], { headers });
    this.ws.on('message', (data) => void this.receive(String(data)));
    this.ws.on('close', () => {
      for (const p of this.pending.values()) p.reject(new OcppError('ConnectionClosed'));
      this.pending.clear();
    });
  }

  opened(): Promise<void> {
    return new Promise((resolve, reject) => {
      this.ws.once('open', () => resolve());
      this.ws.once('error', reject);
      this.ws.once('unexpected-response', (_req, res) => reject(new Error(`HTTP ${res.statusCode} on upgrade`)));
    });
  }

  closed(): Promise<void> {
    return new Promise((resolve) => this.ws.once('close', () => resolve()));
  }

  get isOpen(): boolean {
    return this.ws.readyState === WebSocket.OPEN;
  }

  /** Simulates a network drop: no close frame, the CSMS sees a dead socket. */
  drop(): void {
    this.ws.terminate();
  }

  close(): void {
    this.ws.close();
  }

  call(action: string, payload: Payload): Promise<Payload> {
    const id = randomUUID();
    this.send([2, id, action, payload]);
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this.pending.delete(id);
        reject(new OcppError('Timeout', `${action}: no answer in ${CALL_TIMEOUT_MS} ms`));
      }, CALL_TIMEOUT_MS);
      this.pending.set(id, {
        resolve: (p) => (clearTimeout(timer), resolve(p)),
        reject: (e) => (clearTimeout(timer), reject(e)),
      });
    });
  }

  private send(frame: Frame): void {
    this.log(`→ ${JSON.stringify(frame)}`);
    this.ws.send(JSON.stringify(frame));
  }

  private async receive(raw: string): Promise<void> {
    this.log(`← ${raw}`);
    const frame = JSON.parse(raw) as Frame;
    if (frame[0] === 2) {
      const [, id, action, payload] = frame;
      try {
        this.send([3, id, await this.onCall(action, payload)]);
      } catch (e) {
        const code = e instanceof OcppError ? e.code : 'InternalError';
        this.send([4, id, code, e instanceof Error ? e.message : String(e), {}]);
      }
      return;
    }
    const pending = this.pending.get(frame[1]);
    if (!pending) return;
    this.pending.delete(frame[1]);
    if (frame[0] === 3) pending.resolve(frame[2]);
    else pending.reject(new OcppError(frame[2], frame[3]));
  }
}
