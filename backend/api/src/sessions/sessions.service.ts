import { randomBytes } from 'node:crypto';
import {
  HttpStatus,
  Inject,
  Injectable,
  Logger,
  type OnApplicationBootstrap,
  type OnModuleDestroy,
} from '@nestjs/common';
import { type ChargingSession as Row, Prisma } from '@prisma/client';
import { isUUID } from 'class-validator';
import type Redis from 'ioredis';
import { ProblemException } from '../common/problem';
import { REDIS } from '../infra/infra.module';
import { CSMS_ALIVE_KEY } from '../stations/station-events';
import type { StartSessionDto } from './dto/start-session.dto';
import { type CommandResult, OcppCommands } from './ocpp-commands';
import type { TransactionEvent } from './session-events';
import { ended, PAGE, SessionsRepository, type StartTarget } from './sessions.repository';

/** OpenAPI `ChargingSession`. */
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
  receiptUrl: string | null;
  failureReason: string | null;
}

/** Spec charging-session: no TransactionStarted within 60 s → failed. */
export const START_TIMEOUT_MS = 60_000;
/** Spec charging-session: station offline > 10 min without StopTransaction → failed. */
export const OFFLINE_LIMIT_MS = 10 * 60_000;
const SWEEP_MS = 10_000;
/** Connector states a RemoteStart can work from: `occupied` = cable already in (Preparing). */
const STARTABLE = new Set(['available', 'occupied']);
const ACTIVE = ['pending', 'authorized', 'charging', 'stopping'] as const;

@Injectable()
export class SessionsService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(SessionsService.name);
  private sweep: NodeJS.Timeout | undefined;

  constructor(
    private readonly repo: SessionsRepository,
    private readonly commands: OcppCommands,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  // ponytail: an in-process timer, harmless on several API replicas (guarded UPDATE); a BullMQ job once workers/ exists.
  onApplicationBootstrap(): void {
    this.sweep = setInterval(() => void this.expire().catch((e: unknown) => this.logger.error(e)), SWEEP_MS);
  }

  onModuleDestroy(): void {
    clearInterval(this.sweep);
  }

  async start(userId: string, key: string | undefined, input: StartSessionDto): Promise<ChargingSession> {
    const { amount, energyWh } = input.limit;
    if (!key || !isUUID(key) || (amount === undefined) === (energyWh === undefined)) {
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    }
    const retried = await this.repo.findByKey(userId, key);
    if (retried) return toApi(retried);
    const connector = await this.startable(input.connectorId);

    // TODO(Н6, ledger): hold limit × tariff first, `pending → authorized` on success, 402 on low balance.
    const [session, created] = await this.create(userId, key, {
      stationId: connector.stationId,
      connectorId: connector.id,
      activeConnectorId: connector.id,
      limitAmount: amount === undefined ? null : BigInt(amount),
      limitEnergyWh: energyWh ?? null,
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
    if (!STARTABLE.has(connector.status)) throw new ProblemException(HttpStatus.CONFLICT, 'connector_unavailable');
    return connector;
  }

  /** A racing retry with the same key returns the winner's row; a busy connector is 409. */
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
      throw new ProblemException(HttpStatus.CONFLICT, 'connector_busy');
    }
  }

  async list(userId: string, cursor?: string): Promise<{ items: ChargingSession[]; nextCursor: string | null }> {
    if (cursor !== undefined && !isUUID(cursor))
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const rows = await this.repo.list(userId, cursor);
    const items = rows.slice(0, PAGE).map(toApi);
    return { items, nextCursor: rows.length > PAGE ? (items.at(-1)?.id ?? null) : null };
  }

  async get(userId: string, id: string): Promise<ChargingSession> {
    const row = await this.repo.find(userId, id);
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return toApi(row);
  }

  /** charging → stopping + RemoteStop; before the start → cancelled; stopping → nothing to do. */
  async stop(userId: string, id: string): Promise<void> {
    const row = await this.repo.find(userId, id);
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    if (await this.repo.transition(id, ['pending', 'authorized'], { ...ended('cancelled'), status: 'failed' })) return;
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
    if (e.type === 'MeterValuesReceived') return void (await this.repo.meter(e));
    if (e.type === 'TransactionStopped') return void (await this.repo.stopped(e));
    if (await this.repo.started(e)) return;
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
    if (r.status === 'Failed') this.logger.warn(`${r.type} ${r.correlationId} failed: ${r.reason ?? ''}`);
    if (r.type === 'RemoteStopTransaction') {
      await this.repo.transition(r.correlationId, ['stopping'], { status: 'charging' });
      return;
    }
    const reason = r.status === 'Rejected' ? 'station_rejected' : 'station_unreachable';
    await this.repo.transition(r.correlationId, ['pending', 'authorized'], { ...ended(reason), status: 'failed' });
  }

  /** Time-based transitions: no start within 60 s; station offline > 10 min. */
  async expire(): Promise<void> {
    const starts = await this.repo.expireStarts(new Date(Date.now() - START_TIMEOUT_MS));
    if (starts) this.logger.warn(`${starts} session(s) failed: no start within ${START_TIMEOUT_MS / 1000} s`);
    // Adapter down (no csms:alive) says nothing about stations: online flags are frozen, the rule waits.
    if (!(await this.redis.exists(CSMS_ALIVE_KEY))) return;
    const offline = await this.repo.failOffline(new Date(Date.now() - OFFLINE_LIMIT_MS));
    if (offline) this.logger.warn(`${offline} session(s) failed: station offline > 10 min, manual review`);
  }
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
  receiptUrl: null,
  failureReason: r.failureReason,
});
