import { createHash } from 'node:crypto';
import { Inject, Injectable, Logger, type OnModuleDestroy, type OnModuleInit } from '@nestjs/common';
import type { DevicePlatform } from '@prisma/client';
import { type ConnectionOptions, Queue, Worker } from 'bullmq';
import type Redis from 'ioredis';
import { ENV, Env } from '../config/env';
import { REDIS } from '../infra/infra.module';
import { type PushMessage, PushProvider } from './providers/push.provider';
import { PushRepository } from './push.repository';

const QUEUE = 'push';
/** Spec notifications: retries with backoff — 10, 20, 40, 80 s, then the job is kept as failed for a week. */
const JOB = {
  attempts: 5,
  backoff: { type: 'exponential', delay: 10_000 },
  removeOnComplete: true,
  removeOnFail: { age: 7 * 86_400 },
};
/** How long an eventId is remembered: one push per event even when it is reported again. */
const DEDUP_SEC = 86_400;

interface PushJob extends PushMessage {
  token: string;
}

/**
 * Push to all devices of a user, one BullMQ job per device (a failed device is
 * retried alone). Dedup by `eventId` (spec notifications).
 * ponytail: the worker runs inside the API process; move it to backend/workers
 * with the first heavy worker (Webkassa, payments) — this file moves as is.
 */
@Injectable()
export class PushService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(PushService.name);
  private queue!: Queue<PushJob>;
  private worker!: Worker<PushJob>;

  constructor(
    private readonly repo: PushRepository,
    private readonly provider: PushProvider,
    @Inject(ENV) private readonly env: Env,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  onModuleInit(): void {
    const connection = bullConnection(this.env.redisUrl);
    this.queue = new Queue<PushJob>(QUEUE, { connection });
    this.worker = new Worker<PushJob>(QUEUE, (job) => this.deliver(job.data), { connection, concurrency: 10 });
    this.worker.on('failed', (job, e) =>
      this.logger.warn(`push ${job?.data.kind ?? ''} attempt ${job?.attemptsMade ?? 0} failed: ${e.message}`),
    );
  }

  async onModuleDestroy(): Promise<void> {
    await this.worker.close();
    await this.queue.close();
  }

  register(userId: string, token: string, platform: DevicePlatform): Promise<void> {
    return this.repo.register(userId, token, platform);
  }

  unregister(userId: string, token: string): Promise<void> {
    return this.repo.unregister(userId, token);
  }

  /** Once per `eventId`: later calls with the same id are dropped before touching the DB. */
  async notify(userId: string, msg: PushMessage, eventId: string): Promise<void> {
    if (!(await this.redis.set(`push:event:${eventId}`, '1', 'EX', DEDUP_SEC, 'NX'))) return;
    const tokens = await this.repo.tokens(userId);
    await this.queue.addBulk(
      tokens.map((token) => ({
        name: msg.kind,
        data: { ...msg, token },
        // BullMQ ids may not contain ':'; the token is hashed to keep it out of Redis keys.
        opts: { ...JOB, jobId: `${eventId}|${createHash('sha256').update(token).digest('hex').slice(0, 16)}` },
      })),
    );
  }

  private async deliver({ token, kind, sessionId }: PushJob): Promise<void> {
    if ((await this.provider.send(token, { kind, sessionId })) === 'gone') await this.repo.drop(token);
  }
}

/** BullMQ needs its own connections (blocking commands, no per-request retry limit). */
export function bullConnection(url: string): ConnectionOptions {
  const u = new URL(url);
  return {
    host: u.hostname,
    port: Number(u.port || 6379),
    db: Number(u.pathname.slice(1) || 0),
    ...(u.username ? { username: decodeURIComponent(u.username) } : {}),
    ...(u.password ? { password: decodeURIComponent(u.password) } : {}),
    ...(u.protocol === 'rediss:' ? { tls: {} } : {}),
    maxRetriesPerRequest: null,
  };
}
