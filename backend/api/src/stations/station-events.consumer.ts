import { Inject, Injectable, Logger, type OnApplicationBootstrap, type OnModuleDestroy } from '@nestjs/common';
import type Redis from 'ioredis';
import { REDIS } from '../infra/infra.module';
import { RealtimeService } from '../realtime/realtime.service';
import { parseObject, StreamConsumer } from '../infra/stream-consumer';
import { isTransactionEvent, parseTransactionEvent } from '../sessions/session-events';
import { SessionsService } from '../sessions/sessions.service';
import { connectorStatus, parseEvent, type StationEvent } from './station-events';
import { StationsRepository } from './stations.repository';
import { StationsService } from './stations.service';

/**
 * `ocpp.events` → `stations.online`, `connectors.status` (+ push to `/ws/stations`), charging sessions
 * (ADR-0012). Every event sets absolute state or is a guarded transition, so
 * redelivery after a crash is harmless. A new group starts from the stream
 * head, so the first deploy replays history into the current state.
 */
@Injectable()
export class StationEventsConsumer implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(StationEventsConsumer.name);
  private readonly loop = new StreamConsumer('ocpp.events', 'api', (json) => this.handle(json), this.logger);

  constructor(
    @Inject(REDIS) private readonly redis: Redis,
    private readonly repo: StationsRepository,
    private readonly sessions: SessionsService,
    private readonly stations: StationsService,
    private readonly realtime: RealtimeService,
  ) {}

  onApplicationBootstrap(): Promise<void> {
    return this.loop.start(this.redis.duplicate());
  }

  onModuleDestroy(): Promise<void> {
    return this.loop.stop();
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
      return found ? this.push(event.stationId) : this.logger.warn(`unknown station ${event.stationId}`);
    }
    const status = connectorStatus(event.status);
    if (event.connectorId === 0 || !status) return; // 0 = whole station: online covers it
    const found = await this.repo.setConnectorStatus(event.stationId, event.connectorId, status);
    if (found) await this.push(event.stationId);
    else this.logger.warn(`unknown connector ${event.stationId}/${event.connectorId}`);
  }

  /** `station.status` on `/ws/stations`: the whole summary, same shape as GET /stations. */
  private async push(ocppId: string): Promise<void> {
    const station = await this.stations.summaryByOcppId(ocppId);
    if (station) await this.realtime.publish('stations', { type: 'station.status', station });
  }

  private async transaction(raw: Partial<Record<string, unknown>>, json: string): Promise<void> {
    const e = parseTransactionEvent(raw);
    if (!e) return this.logger.warn(`skipped event: ${json.slice(0, 200)}`);
    await this.sessions.onTransactionEvent(e);
  }
}
