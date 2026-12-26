import { randomBytes } from 'node:crypto';
import {
  HttpStatus,
  Inject,
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
  type OnModuleInit,
} from '@nestjs/common';
import { type ChargingSession as Row, Prisma } from '@prisma/client';
import { isUUID } from 'class-validator';
import type Redis from 'ioredis';
import { ProblemException } from '../common/problem';
import { REDIS } from '../infra/infra.module';
import { LedgerService } from '../ledger/ledger.service';
import { account, capture, charge, type Entry, release } from '../ledger/postings';
import type { PushKind } from '../push/providers/push.provider';
import { PushService } from '../push/push.service';
import { RealtimeService } from '../realtime/realtime.service';
import { CSMS_ALIVE_KEY } from '../stations/station-events';
import type { StartSessionDto } from './dto/start-session.dto';
import { type CommandResult, OcppCommands } from './ocpp-commands';
import type { TransactionEvent } from './session-events';
import { RESERVE_TIYN, stopReason } from './session-money';
import { ended, PAGE, type SessionClient, SessionsRepository, type StartTarget } from './sessions.repository';

/** OpenAPI `ChargingSession`. */
export interface SessionPage {
  items: ChargingSession[];
  nextCursor: string | null;
}

/** OpenAPI `AdminSessionPage`; `client` null — the account is deleted. */
export type AdminSessionPage = {
  items: (ChargingSession & { client: SessionClient | null })[];
  nextCursor: string | null;
};

export interface ChargingSession {
  id: string;
  status: Row['status'];
  stationId: string;
  connectorId: string;
  startedAt: string;
  endedAt: string | null;
  energyWh: number;
  powerW: number;
  socPercent: number | null;
  cost: number;
  stopReason: string | null;
  receiptUrl: string | null;
  /** Admin's history of a client only (spec wallet-payments). */
  refunded?: number;
  failureReason: string | null;
}

/** Spec charging-session: no TransactionStarted within 60 s → failed. */
export const START_TIMEOUT_MS = 60_000;
/** Spec charging-session: station offline > 10 min without StopTransaction → failed. */
export const OFFLINE_LIMIT_MS = 10 * 60_000;
/** A charging connector `available` this long without StopTransaction → the station lost it (`station_reset`). */
export const RESET_GRACE_MS = 60_000;
const SWEEP_MS = 10_000;
/** Connector states a RemoteStart can work from: `occupied` = cable already in (Preparing). */
const STARTABLE = new Set(['available', 'occupied']);
const ACTIVE = ['pending', 'authorized', 'charging', 'stopping'] as const;

@Injectable()
export class SessionsService implements OnModuleInit, OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(SessionsService.name);
  private sweep: NodeJS.Timeout | undefined;

  constructor(
    private readonly repo: SessionsRepository,
    private readonly commands: OcppCommands,
    private readonly ledger: LedgerService,
    private readonly realtime: RealtimeService,
    private readonly notifications: PushService,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  /** `/v1/ws/sessions/{id}`: `session.update` for the owner only (a foreign id → 4403). */
  onModuleInit(): void {
    this.realtime.route({
      path: /^\/v1\/ws\/sessions\/([0-9a-f-]{36})$/,
      channel: (m) => `session:${m[1]}`,
      allow: async (user, m) => user.role === 'client' && (await this.repo.find(user.sub, m[1]!)) !== null,
    });
  }

  /**
   * The whole session, same shape as GET /sessions/{id}: the client replaces its state.
   * Plus a push for states worth hearing with the app closed — once per state (eventId).
   */
  private async push(ids: (string | null)[]): Promise<void> {
    for (const id of ids) {
      const row = id ? await this.repo.byId(id) : null;
      if (!row) continue;
      await this.realtime.publish(`session:${row.id}`, { type: 'session.update', session: toApi(row) });
      const kind = pushKind(row);
      if (kind && row.userId) {
        await this.notifications.notify(row.userId, { kind, sessionId: row.id }, `session.${row.id}.${kind}`);
      }
    }
  }

  // ponytail: an in-process timer, harmless on several API replicas (guarded UPDATE); a BullMQ job once workers/ exists.
  onApplicationBootstrap(): void {
    this.sweep = setInterval(
      () =>
        void this.expire()
          .then(() => this.settlePending())
          .catch((e: unknown) => this.logger.error(e)),
      SWEEP_MS,
    );
  }

  onModuleDestroy(): void {
    clearInterval(this.sweep);
  }

  async start(userId: string, key: string | undefined, input: StartSessionDto): Promise<ChargingSession> {
    if (!key || !isUUID(key)) throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const retried = await this.repo.findByKey(userId, key);
    if (retried) return toApi(retried);
    const connector = await this.startable(input.connectorId);
    if (await this.repo.hasActive(userId)) throw new ProblemException(HttpStatus.CONFLICT, 'session_active');
    // Spec: 100 ₸ stay on the balance — the app sends the client to top up.
    if ((await this.ledger.balance(account.wallet(userId))) <= RESERVE_TIYN) {
      throw new ProblemException(HttpStatus.PAYMENT_REQUIRED, 'insufficient_funds');
    }
    const [session, created] = await this.create(userId, key, {
      stationId: connector.stationId,
      connectorId: connector.id,
      activeConnectorId: connector.id,
      pricePerKwh: connector.station.pricePerKwh,
    });
    if (created) {
      // A failed send leaves the session `authorized`: the 60 s sweep fails it and frees the connector.
      await this.commands.send(session.id, {
        type: 'RemoteStartTransaction',
        stationId: connector.station.ocppId,
        connectorId: connector.ocppConnectorId,
        idTag: session.idTag,
      });
    }
    return toApi(session);
  }

  private async startable(connectorId: string): Promise<StartTarget> {
    const connector = await this.repo.connector(connectorId);
    if (!connector) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    if (!connector.station.online || !(await this.redis.exists(CSMS_ALIVE_KEY))) {
      throw new ProblemException(HttpStatus.CONFLICT, 'station_offline');
    }
    if (!connector.station.enabled) throw new ProblemException(HttpStatus.CONFLICT, 'station_disabled');
    if (!STARTABLE.has(connector.status)) throw new ProblemException(HttpStatus.CONFLICT, 'connector_unavailable');
    return connector;
  }

  /**
   * Created `authorized` at once (`pending` is never seen). The unique indexes
   * decide races: the same key returns the winner's row; a second charging of
   * the same wallet or a busy connector is 409.
   */
  private async create(
    userId: string,
    idempotencyKey: string,
    data: Omit<Prisma.ChargingSessionUncheckedCreateInput, 'userId' | 'idempotencyKey' | 'idTag'>,
  ): Promise<[Row, boolean]> {
    try {
      const row = await this.repo.create({
        ...data,
        userId,
        idempotencyKey,
        status: 'authorized',
        // OCPP CiString20, unique per session: SteVe allows one transaction per tag.
        idTag: randomBytes(10).toString('hex').toUpperCase(),
      });
      return [row, true];
    } catch (e) {
      if (!(e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002')) throw e;
      const raced = await this.repo.findByKey(userId, idempotencyKey);
      if (raced) return [raced, false];
      const own = await this.repo.hasActive(userId);
      throw new ProblemException(HttpStatus.CONFLICT, own ? 'session_active' : 'connector_busy');
    }
  }

  list(userId: string, cursor?: string): Promise<SessionPage> {
    return this.page({ userId }, cursor);
  }

  /** A station's sessions for its partner (check ownership first). No client receipt: it is the client's document. */
  async listForStation(stationId: string, cursor?: string): Promise<SessionPage> {
    const page = await this.page({ stationId }, cursor);
    return { ...page, items: page.items.map((s) => ({ ...s, receiptUrl: null })) };
  }

  /** The admin's station page (check the station first): the client's receipt stays out. */
  async listWithClients(stationId: string, cursor?: string): Promise<AdminSessionPage> {
    const page = await this.listForStation(stationId, cursor);
    const clients = await this.repo.clientsOf(page.items.map((s) => s.id));
    return { ...page, items: page.items.map((s) => ({ ...s, client: clients.get(s.id) ?? null })) };
  }

  private async page(where: { userId: string } | { stationId: string }, cursor?: string): Promise<SessionPage> {
    if (cursor !== undefined && !isUUID(cursor))
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const rows = await this.repo.list(where, cursor);
    const items = rows.slice(0, PAGE).map(toApi);
    return { items, nextCursor: rows.length > PAGE ? (items.at(-1)?.id ?? null) : null };
  }

  async get(userId: string, id: string): Promise<ChargingSession> {
    const row = await this.repo.find(userId, id);
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return toApi(row);
  }

  async stop(userId: string, id: string): Promise<void> {
    await this.stopOnce(userId, id);
    await this.push([id]);
  }

  /** charging → stopping + RemoteStop; before the start → cancelled; stopping → nothing to do. */
  private async stopOnce(userId: string, id: string): Promise<void> {
    const row = await this.repo.find(userId, id);
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    if (await this.repo.transition(id, ['pending', 'authorized'], { ...ended('cancelled'), status: 'failed' })) {
      return this.settle(id);
    }
    if (row.ocppTransactionId !== null && (await this.repo.transition(id, ['charging'], { status: 'stopping' }))) {
      const { ocppId } = (await this.repo.connector(row.connectorId))!.station;
      return this.commands.send(id, {
        type: 'RemoteStopTransaction',
        stationId: ocppId,
        transactionId: row.ocppTransactionId,
      });
    }
    const now = await this.repo.find(userId, id);
    if (now && (ACTIVE as readonly string[]).includes(now.status)) return; // stopping (or raced into it)
    throw new ProblemException(HttpStatus.CONFLICT, 'session_finished');
  }

  /** Station-driven transitions; replays match no row (sessions.repository). */
  async onTransactionEvent(e: TransactionEvent): Promise<void> {
    if (e.type === 'MeterValuesReceived') return this.metered(e);
    if (e.type === 'TransactionStopped') {
      const rows = await this.repo.stopped(e);
      for (const { id, unpaid } of rows) {
        if (unpaid > 0n)
          this.logger.warn(`session ${id}: ${unpaid} tiyn of energy reported after settlement, not charged`);
        await this.settle(id);
      }
      return this.push(rows.map((r) => r.id));
    }
    const started = await this.repo.started(e);
    if (started) return this.push([started]);
    const late = await this.repo.adoptLateStart(e);
    if (late) {
      // Started after its session failed: nobody pays for it, stop it now.
      this.logger.warn(`late start ${e.stationId} tx ${e.transactionId}: RemoteStop`);
      return this.commands.send(late, {
        type: 'RemoteStopTransaction',
        stationId: e.stationId,
        transactionId: e.transactionId,
      });
    }
    // Started at the station without the app (RFID, local tag) or a replay.
    this.logger.warn(`no session for ${e.stationId} tx ${e.transactionId}`);
  }

  /**
   * RemoteStart refused → failed (`station_rejected` by the station,
   * `station_unreachable` when it never got there). RemoteStop refused →
   * back to charging, the client may retry; a real stop still completes it.
   */
  async onCommandResult(r: CommandResult): Promise<void> {
    if (r.status === 'Accepted' || !isUUID(r.correlationId)) return;
    if (r.type !== 'RemoteStartTransaction' && r.type !== 'RemoteStopTransaction') return; // late Reset / Unlock answer
    if (r.status === 'Failed') this.logger.warn(`${r.type} ${r.correlationId} failed: ${r.reason ?? ''}`);
    if (r.type === 'RemoteStopTransaction') {
      if (await this.repo.transition(r.correlationId, ['stopping'], { status: 'charging' })) {
        await this.push([r.correlationId]);
      }
      return;
    }
    const reason = r.status === 'Rejected' ? 'station_rejected' : 'station_unreachable';
    if (
      await this.repo.transition(r.correlationId, ['pending', 'authorized'], { ...ended(reason), status: 'failed' })
    ) {
      await this.settle(r.correlationId);
      await this.push([r.correlationId]);
    }
  }

  /** Battery full or about 100 ₸ left → charging → stopping + RemoteStop by the system. */
  private async metered(e: Extract<TransactionEvent, { type: 'MeterValuesReceived' }>): Promise<void> {
    const row = await this.repo.meter(e);
    if (!row) {
      const failed = await this.repo.failedByTransaction(e);
      if (!failed) return;
      // Closed while the station was away, yet it still charges: nobody pays. Every sample repeats the stop until it works.
      this.logger.warn(`session ${failed} is closed, station ${e.stationId} still charges: RemoteStop`);
      return this.commands.send(failed, {
        type: 'RemoteStopTransaction',
        stationId: e.stationId,
        transactionId: e.transactionId,
      });
    }
    if (row.status !== 'charging') return this.push([row.id]);
    const reason = stopReason(row, row.userId === null ? null : await this.ledger.balance(account.wallet(row.userId)));
    const stopping =
      reason !== null &&
      (await this.repo.transition(row.id, ['charging'], { status: 'stopping', stopReason: reason })) > 0;
    if (stopping) {
      // The stop first: the WS update and the push must not delay it.
      this.logger.log(`session ${row.id}: ${reason}, RemoteStop`);
      await this.commands.send(row.id, {
        type: 'RemoteStopTransaction',
        stationId: e.stationId,
        transactionId: e.transactionId,
      });
    }
    await this.push([row.id]); // live values; `stopping` + stopReason is the app's warning
  }

  /**
   * Final session → the cost leaves the wallet, once. Never below zero: what
   * the wallet cannot cover is not charged (customer, 2026-12-19) and is logged.
   */
  async settle(id: string): Promise<void> {
    let owner: string | undefined;
    const settled = await this.repo.settle(id, async (tx, row) => {
      const userId = (owner = row.userId!); // settleable: userId not null
      const post = (kind: 'capture' | 'release', entries: Entry[]) =>
        this.ledger.post({ idempotencyKey: `session:${row.id}:settle`, kind, entries }, tx);
      if (row.holdAmount > 0n) {
        // Started before 2026-12-19, with a hold: close it as it was opened.
        if (row.cost > 0n) await post('capture', capture(userId, row.holdAmount, row.cost));
        else await post('release', release(userId, row.holdAmount));
        return row.cost;
      }
      const wallet = await this.ledger.balance(account.wallet(userId), tx);
      const charged = row.cost < wallet ? row.cost : wallet;
      if (charged > 0n) await post('capture', charge(userId, charged));
      if (charged < row.cost)
        this.logger.warn(`session ${row.id}: ${row.cost - charged} tiyn not covered by the wallet`);
      return charged;
    });
    if (settled && owner) this.realtime.walletChanged(owner);
  }

  /** Time-based transitions: no start within 60 s; station offline > 10 min; transaction lost by the station. */
  async expire(): Promise<void> {
    const starts = await this.repo.expireStarts(new Date(Date.now() - START_TIMEOUT_MS));
    if (starts.length)
      this.logger.warn(`${starts.length} session(s) failed: no start within ${START_TIMEOUT_MS / 1000} s`);
    await this.push(starts);
    // Adapter down (no csms:alive) says nothing about stations: online flags are frozen, the rule waits.
    if (!(await this.redis.exists(CSMS_ALIVE_KEY))) return;
    const offline = await this.repo.failOffline(new Date(Date.now() - OFFLINE_LIMIT_MS));
    if (offline.length)
      this.logger.warn(`${offline.length} session(s) failed: station offline > 10 min, manual review`);
    await this.push(offline);
    const reset = await this.repo.failReset(new Date(Date.now() - RESET_GRACE_MS));
    if (reset.length)
      this.logger.warn(`${reset.length} session(s) failed: connector available without StopTransaction, manual review`);
    await this.push(reset);
  }

  /** Bulk transitions (timeouts, offline, reset) and crashes leave sessions unpaid: settle them here. */
  async settlePending(): Promise<void> {
    for (const id of await this.repo.unsettled()) await this.settle(id);
  }
}

/** Spec notifications: started, finished, stopped on a low balance; a start that never happened is shown in the app. */
export function pushKind(r: Pick<Row, 'status' | 'stopReason' | 'ocppTransactionId'>): PushKind | null {
  if (r.status === 'charging') return 'charging_started';
  if (r.status === 'stopping' && r.stopReason === 'low_balance') return 'charging_low_balance';
  if (r.status === 'completed') return 'charging_completed';
  if (r.status === 'failed' && r.ocppTransactionId !== null) return 'charging_failed'; // e.g. station offline
  return null;
}

export const toApi = (r: Row): ChargingSession => ({
  id: r.id,
  status: r.status,
  stationId: r.stationId,
  connectorId: r.connectorId,
  startedAt: r.startedAt.toISOString(),
  endedAt: r.endedAt?.toISOString() ?? null,
  energyWh: r.energyWh,
  powerW: r.powerW,
  socPercent: r.socPercent,
  cost: Number(r.cost),
  stopReason: r.stopReason,
  receiptUrl: r.receiptUrl,
  failureReason: r.failureReason,
});
