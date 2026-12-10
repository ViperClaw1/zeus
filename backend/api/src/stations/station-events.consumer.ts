import { hostname } from 'node:os';
import { Inject, Injectable, Logger, type OnApplicationBootstrap, type OnModuleDestroy } from '@nestjs/common';
import type Redis from 'ioredis';
import { REDIS } from '../infra/infra.module';
import { isTransactionEvent, parseTransactionEvent } from '../sessions/session-events';
import { SessionsService } from '../sessions/sessions.service';
import { connectorStatus, parseEvent, type StationEvent } from './station-events';
import { StationsRepository } from './stations.repository';

const STREAM = 'ocpp.events';
const GROUP = 'api';

/**
 * `ocpp.events` → `stations.online`, `connectors.status` (ADR-0012). Every
 * event sets absolute state, so redelivery after a crash is harmless; acked
 * only after the write. A new group starts from the stream head, so the
 * first deploy replays history into the current state. A blocking read needs
 * its own connection.
 */
@Injectable()
export class StationEventsConsumer implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(StationEventsConsumer.name);
  private readonly consumer = `${hostname()}-${process.pid}`;
  private conn: Redis | undefined;
  private running = false;
  private loop: Promise<void> | undefined;

  constructor(
    @Inject(REDIS) private readonly redis: Redis,
    private readonly repo: StationsRepository,
    private readonly sessions: SessionsService,
  ) {}

  async onApplicationBootstrap(): Promise<void> {
    this.conn = this.redis.duplicate();
    await createGroup(this.conn);
    this.running = true;
    this.loop = this.run(this.conn);
  }

  async onModuleDestroy(): Promise<void> {
    this.running = false;
    this.conn?.disconnect();
    await this.loop;
  }

  private async run(conn: Redis): Promise<void> {
    let cursor = '0'; // own pending entries first, then new ones
    while (this.running) {
      try {
        const res = (await conn.xreadgroup(
          'GROUP',
          GROUP,
          this.consumer,
          'COUNT',
          100,
          'BLOCK',
          5000,
          'STREAMS',
          STREAM,
          cursor,
        )) as [string, [string, string[]][]][] | null;
        const entries = res?.[0]?.[1] ?? [];
        if (cursor === '0' && entries.length === 0) cursor = '>';
        for (const [id, fields] of entries) {
          await this.handle(fields[1] ?? '');
          await conn.xack(STREAM, GROUP, id);
        }
      } catch (e) {
        if (!this.running) return;
        // Stream or group gone (FLUSHDB, manual cleanup): recreate, start over.
        if (String(e).includes('NOGROUP')) {
          await createGroup(conn).catch(() => undefined);
          cursor = '0';
          continue;
        }
        this.logger.error(e);
        await new Promise((r) => setTimeout(r, 1000));
      }
    }
  }

  /** Bad or unknown events are logged and acked: retrying cannot fix them. */
  async handle(json: string): Promise<void> {
    const raw = parseObject(json);
    if (raw && isTransactionEvent(raw.type)) return this.transaction(raw, json);
    let event: StationEvent | null = null;
    try {
      event = parseEvent(json);
    } catch {
      // not JSON
    }
    if (!event) return this.logger.warn(`skipped event: ${json.slice(0, 200)}`);
    if (event.type !== 'ConnectorStatusChanged') {
      const found = await this.repo.setOnline(event.stationId, event.type === 'StationConnected');
      if (!found) this.logger.warn(`unknown station ${event.stationId}`);
      return;
    }
    const status = connectorStatus(event.status);
    if (event.connectorId === 0 || !status) return; // 0 = whole station: online covers it
    const found = await this.repo.setConnectorStatus(event.stationId, event.connectorId, status);
    if (!found) this.logger.warn(`unknown connector ${event.stationId}/${event.connectorId}`);
  }

  private async transaction(raw: Partial<Record<string, unknown>>, json: string): Promise<void> {
    const e = parseTransactionEvent(raw);
    if (!e) return this.logger.warn(`skipped event: ${json.slice(0, 200)}`);
    await this.sessions.onTransactionEvent(e);
  }
}

const parseObject = (json: string): Partial<Record<string, unknown>> | null => {
  try {
    const v: unknown = JSON.parse(json);
    return v && typeof v === 'object' ? (v as Partial<Record<string, unknown>>) : null;
  } catch {
    return null;
  }
};

const createGroup = (conn: Redis) =>
  conn.xgroup('CREATE', STREAM, GROUP, '0', 'MKSTREAM').catch((e: unknown) => {
    if (!String(e).includes('BUSYGROUP')) throw e;
  });
