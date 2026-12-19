import { OcppConnection, OcppError } from './ocpp-j.ts';

/**
 * Virtual DC charge point modelled on SCU EVMS Pro (docs/hardware/stations.md):
 * 2 connectors, energy in Wh with 3 decimals of kWh, SoC in MeterValues.
 * Transaction messages are queued while offline and sent after reconnect, as
 * OCPP 1.6 §4.7 requires from a real station.
 */
export interface StationOptions {
  url: string;
  connectors: number;
  powerKw: number;
  meterIntervalSec: number;
  password?: string;
  /** false = like some real stations: no StatusNotification after a reconnect until asked (TriggerMessage). */
  statusOnReconnect?: boolean;
  log: (line: string) => void;
}

type Status = 'Available' | 'Preparing' | 'Charging' | 'Finishing' | 'Unavailable' | 'Faulted';

interface Transaction {
  id: number;
  idTag: string;
  meterStartWh: number;
  energyWh: number;
  soc: number;
  timer: NodeJS.Timeout;
}

interface Connector {
  status: Status;
  tx?: Transaction;
  /** Set while Faulted: OCPP errorCode + SCU vendor code 600–971 (stations.md). */
  error?: { errorCode: string; vendorErrorCode: string };
}

type Payload = Record<string, unknown>;
const now = () => new Date().toISOString();

export class VirtualStation {
  private conn?: OcppConnection;
  private readonly opts: StationOptions;
  private readonly connectors = new Map<number, Connector>();
  private readonly queue: Array<{ action: string; payload: Payload; done?: (p: Payload) => void }> = [];
  private heartbeat?: NodeJS.Timeout;
  private online = false;
  /** After shutdown(): no reconnects, no timers — lets the process (and tests) exit. */
  private stopped = false;
  private meterTotalWh = 1_000_000;

  constructor(opts: StationOptions) {
    this.opts = opts;
    for (let i = 1; i <= opts.connectors; i++) this.connectors.set(i, { status: 'Available' });
  }

  /** Booted and connected (false during a drop or a Reset reboot). */
  get isOnline(): boolean {
    return this.online;
  }

  /** Cold start: BootNotification, then a status for every connector. */
  async boot(): Promise<void> {
    await this.connect();
    const res = await this.call('BootNotification', {
      chargePointVendor: 'ZEUS-SIM',
      chargePointModel: 'EVMS-320P-SIM',
      firmwareVersion: '0.1.0',
    });
    if (res['status'] !== 'Accepted') throw new Error(`BootNotification ${String(res['status'])}`);
    this.startHeartbeat(Number(res['interval']) || 60);
    await this.sendAllStatuses();
  }

  /** Network loss for `seconds`; transaction messages pile up in the queue. */
  async dropFor(seconds: number): Promise<void> {
    this.opts.log(`!! network down for ${seconds}s`);
    this.online = false;
    const conn = this.conn;
    delete this.conn; // a deliberate drop: no auto-reconnect from the close handler
    conn?.drop();
    await new Promise((r) => setTimeout(r, seconds * 1000));
    await this.reconnect();
  }

  /** After any loss of the socket: reconnect with backoff, report connectors, send what queued up. */
  private async reconnect(): Promise<void> {
    if (this.stopped) return;
    await this.connect();
    this.opts.log(`!! connection back, flushing ${this.queue.length} queued message(s)`);
    if (this.opts.statusOnReconnect !== false) await this.sendAllStatuses();
    await this.flush();
  }

  /**
   * Emergency stop (EPO) or hardware fault: a running transaction is stopped with
   * reason EmergencyStop, then the connector goes Faulted until `recover`.
   */
  async fault(connectorId: number, vendorErrorCode: string, errorCode = 'OtherError'): Promise<void> {
    const c = this.connectors.get(connectorId);
    if (!c) throw new Error(`no connector ${connectorId}`);
    c.error = { errorCode, vendorErrorCode };
    if (c.tx) await this.stopTransaction(connectorId, 'EmergencyStop', 'Faulted');
    else await this.setStatus(connectorId, 'Faulted');
  }

  async recover(connectorId: number): Promise<void> {
    const c = this.connectors.get(connectorId);
    if (!c) throw new Error(`no connector ${connectorId}`);
    delete c.error;
    await this.setStatus(connectorId, 'Available');
  }

  get activeTransactions(): number[] {
    return [...this.connectors.values()].flatMap((c) => (c.tx ? [c.tx.id] : []));
  }

  shutdown(): void {
    this.stopped = true;
    clearInterval(this.heartbeat);
    for (const c of this.connectors.values()) clearInterval(c.tx?.timer);
    this.conn?.close();
  }

  /** Like a real station: retry with backoff 1, 2, 4 … 30 s until the CSMS accepts. */
  private async connect(): Promise<void> {
    for (let delay = 1; !this.stopped; delay = Math.min(delay * 2, 30)) {
      try {
        return await this.connectOnce();
      } catch (e) {
        this.opts.log(`!! connect failed (${e instanceof Error ? e.message : String(e)}), retry in ${delay}s`);
        await new Promise((r) => setTimeout(r, delay * 1000));
      }
    }
  }

  private async connectOnce(): Promise<void> {
    const conn = new OcppConnection(this.opts.url, {
      log: this.opts.log,
      onCall: (action, payload) => this.handle(action, payload),
      ...(this.opts.password ? { password: this.opts.password } : {}),
    });
    await conn.opened();
    this.conn = conn;
    this.online = true;
    void conn.closed().then(() => {
      if (this.conn !== conn) return;
      this.online = false;
      // CSMS closed the socket (restart, crash): a real station reconnects on its own.
      if (!this.stopped) this.reconnect().catch((e: unknown) => this.opts.log(`!! reconnect: ${String(e)}`));
    });
  }

  private startHeartbeat(intervalSec: number): void {
    clearInterval(this.heartbeat);
    if (this.stopped) return; // shut down while BootNotification was in flight
    this.heartbeat = setInterval(() => {
      if (this.online) this.call('Heartbeat', {}).catch(() => undefined);
    }, intervalSec * 1000);
  }

  private call(action: string, payload: Payload): Promise<Payload> {
    if (!this.conn) throw new Error('not connected');
    return this.conn.call(action, payload);
  }

  /** Transaction-related messages: sent now if online, else queued in order. */
  private reliable(action: string, payload: Payload): Promise<Payload> {
    return new Promise((done) => {
      this.queue.push({ action, payload, done });
      if (this.online && this.queue.length === 1) void this.flush();
    });
  }

  private async flush(): Promise<void> {
    while (this.online && this.queue.length) {
      const item = this.queue[0]!;
      try {
        const res = await this.call(item.action, item.payload);
        this.queue.shift();
        item.done?.(res);
      } catch (e) {
        if (e instanceof OcppError && e.code !== 'ConnectionClosed' && e.code !== 'Timeout') {
          this.queue.shift(); // CSMS rejected it: retrying will not help
          item.done?.({});
        } else return;
      }
    }
  }

  private async sendAllStatuses(): Promise<void> {
    for (const [id, c] of this.connectors) await this.sendStatus(id, c.status);
  }

  private async setStatus(connectorId: number, status: Status): Promise<void> {
    this.connectors.get(connectorId)!.status = status;
    if (this.online) await this.sendStatus(connectorId, status).catch(() => undefined);
  }

  private sendStatus(connectorId: number, status: Status): Promise<Payload> {
    const error = this.connectors.get(connectorId)?.error ?? { errorCode: 'NoError' };
    return this.call('StatusNotification', { connectorId, status, ...error, timestamp: now() });
  }

  private readonly handlers: Record<string, (p: Payload) => Payload> = {
    RemoteStartTransaction: (p) => this.remoteStart(Number(p['connectorId'] ?? 1), String(p['idTag'])),
    RemoteStopTransaction: (p) => this.remoteStop(Number(p['transactionId'])),
    UnlockConnector: (p) => ({
      status: this.connectors.get(Number(p['connectorId']))?.tx ? 'UnlockFailed' : 'Unlocked',
    }),
    Reset: () => (this.later(500, () => this.reset()), { status: 'Accepted' }),
    TriggerMessage: (p) => (this.later(100, () => this.trigger(String(p['requestedMessage']))), { status: 'Accepted' }),
    GetConfiguration: (p) => ({ configurationKey: [], unknownKey: (p['key'] as string[] | undefined) ?? [] }),
    ChangeConfiguration: () => ({ status: 'Accepted' }),
    ChangeAvailability: () => ({ status: 'Accepted' }),
    ClearCache: () => ({ status: 'Accepted' }),
  };

  /** Act on a command after answering it. A socket lost meanwhile (drop, shutdown) is logged, not an unhandled rejection. */
  private later(ms: number, act: () => Promise<void>): void {
    setTimeout(() => {
      if (!this.stopped) act().catch((e: unknown) => this.opts.log(`!! command: ${String(e)}`));
    }, ms);
  }

  private handle(action: string, p: Payload): Payload {
    const handler = this.handlers[action];
    if (!handler) throw new OcppError('NotImplemented', `${action} is not simulated`);
    return handler(p);
  }

  private remoteStart(connectorId: number, idTag: string): Payload {
    const c = this.connectors.get(connectorId);
    if (!c || c.status !== 'Available') return { status: 'Rejected' };
    this.later(200, () => this.startTransaction(connectorId, idTag));
    return { status: 'Accepted' };
  }

  private remoteStop(transactionId: number): Payload {
    const entry = [...this.connectors].find(([, c]) => c.tx?.id === transactionId);
    if (!entry) return { status: 'Rejected' };
    this.later(200, () => this.stopTransaction(entry[0], 'Remote'));
    return { status: 'Accepted' };
  }

  private async startTransaction(connectorId: number, idTag: string): Promise<void> {
    await this.setStatus(connectorId, 'Preparing');
    const meterStartWh = Math.round(this.meterTotalWh);
    const res = await this.reliable('StartTransaction', {
      connectorId,
      idTag,
      meterStart: meterStartWh,
      timestamp: now(),
    });
    const info = res['idTagInfo'] as { status?: string } | undefined;
    if (info?.status !== 'Accepted') {
      this.opts.log(`!! StartTransaction not accepted: ${JSON.stringify(res)}`);
      await this.setStatus(connectorId, 'Available');
      return;
    }
    const tx: Transaction = {
      id: Number(res['transactionId']),
      idTag,
      meterStartWh,
      energyWh: 0,
      soc: 20,
      timer: setInterval(() => void this.meter(connectorId), this.opts.meterIntervalSec * 1000),
    };
    this.connectors.get(connectorId)!.tx = tx;
    await this.setStatus(connectorId, 'Charging');
  }

  private meter(connectorId: number): Promise<Payload> | undefined {
    const tx = this.connectors.get(connectorId)?.tx;
    if (!tx) return undefined;
    const wh = (this.opts.powerKw * 1000 * this.opts.meterIntervalSec) / 3600;
    tx.energyWh += wh;
    this.meterTotalWh += wh;
    tx.soc = Math.min(100, tx.soc + 1);
    return this.reliable('MeterValues', {
      connectorId,
      transactionId: tx.id,
      meterValue: [
        {
          timestamp: now(),
          sampledValue: [
            { measurand: 'Energy.Active.Import.Register', unit: 'Wh', value: this.meterTotalWh.toFixed(0) },
            { measurand: 'Power.Active.Import', unit: 'W', value: String(this.opts.powerKw * 1000) },
            { measurand: 'SoC', unit: 'Percent', value: String(tx.soc) },
          ],
        },
      ],
    });
  }

  private async stopTransaction(connectorId: number, reason: string, then: Status = 'Available'): Promise<void> {
    const c = this.connectors.get(connectorId);
    if (!c?.tx) return;
    const { tx } = c;
    clearInterval(tx.timer);
    delete c.tx;
    // EPO cuts power at once: no Finishing, the connector goes straight to Faulted.
    await this.setStatus(connectorId, then === 'Faulted' ? 'Faulted' : 'Finishing');
    await this.reliable('StopTransaction', {
      transactionId: tx.id,
      idTag: tx.idTag,
      meterStop: Math.round(this.meterTotalWh),
      timestamp: now(),
      reason,
    });
    await this.setStatus(connectorId, then);
  }

  private async reset(): Promise<void> {
    for (const [id, c] of this.connectors) if (c.tx) await this.stopTransaction(id, 'SoftReset');
    this.online = false;
    const conn = this.conn;
    delete this.conn; // boot() reconnects; the close handler must not open a second socket
    conn?.close();
    await this.boot();
  }

  private async trigger(message: string): Promise<void> {
    if (message === 'BootNotification') await this.boot();
    else if (message === 'Heartbeat') await this.call('Heartbeat', {});
    else if (message === 'StatusNotification') await this.sendAllStatuses();
    else if (message === 'MeterValues') for (const id of this.connectors.keys()) await this.meter(id);
  }
}
