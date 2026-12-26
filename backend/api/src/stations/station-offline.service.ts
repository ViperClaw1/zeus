import { Inject, Injectable, Logger, type OnApplicationBootstrap, type OnModuleDestroy } from '@nestjs/common';
import type Redis from 'ioredis';
import { REDIS } from '../infra/infra.module';
import { PushService } from '../push/push.service';
import { CSMS_ALIVE_KEY } from './station-events';
import { StationsRepository } from './stations.repository';

/** Spec notifications: «станция офлайн > 5 мин». Shorter drops (link blinking) never reach the owner. */
export const OFFLINE_PUSH_AFTER_MS = 5 * 60_000;
/** Outages older than this are not pushed: a station dead for days (or a first deploy) does not flood the owner. */
const LOOKBACK_MS = 24 * 3600_000;
const SWEEP_MS = 60_000;

/**
 * Push `station_offline` to the owning partner, once per outage: the dedup key
 * carries `offline_since`, which is reset only by a reconnect. The admin gets the
 * Telegram alert `StationOffline` instead (the admin panel is web, no push).
 * ponytail: an in-process timer like the sessions sweep; a BullMQ repeatable job once backend/workers exists.
 */
@Injectable()
export class StationOfflineService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(StationOfflineService.name);
  private timer: NodeJS.Timeout | undefined;

  constructor(
    private readonly repo: StationsRepository,
    private readonly push: PushService,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  onApplicationBootstrap(): void {
    this.timer = setInterval(() => void this.notify().catch((e: unknown) => this.logger.error(e)), SWEEP_MS);
  }

  onModuleDestroy(): void {
    clearInterval(this.timer);
  }

  /** Returns how many stations were handed to the push queue (repeats are dropped there by eventId). */
  async notify(now = new Date()): Promise<number> {
    // Adapter down (no csms:alive): online flags are frozen, they say nothing about the stations.
    if (!(await this.redis.exists(CSMS_ALIVE_KEY))) return 0;
    const stations = await this.repo.offlineBetween(
      new Date(now.getTime() - LOOKBACK_MS),
      new Date(now.getTime() - OFFLINE_PUSH_AFTER_MS),
    );
    for (const s of stations) {
      await this.push.notify(
        s.partnerId,
        { kind: 'station_offline', stationId: s.id },
        `station.${s.id}.offline.${s.offlineSince.getTime()}`,
      );
    }
    return stations.length;
  }
}
