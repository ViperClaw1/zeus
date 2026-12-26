import { createHash } from 'node:crypto';
import { Inject, Injectable, Logger, type OnModuleDestroy, type OnModuleInit } from '@nestjs/common';
import { Queue, Worker } from 'bullmq';
import { ENV, Env } from '../config/env';
import { bullConnection } from '../push/push.service';
import { SmsProvider } from './providers/sms.provider';

const QUEUE = 'sms';
/**
 * ADR-0014: 3 attempts, 5 s then 10 s. The whole run ends in ~15 s, well inside
 * the 60 s resend pause, so a retry can never deliver a code that was replaced.
 * Jobs hold the code: none is kept after it ends.
 */
const JOB = { attempts: 3, backoff: { type: 'exponential', delay: 5_000 }, removeOnComplete: true, removeOnFail: true };

export interface SmsJob {
  phone: string;
  text: string;
  /** Epoch ms: a job picked up later (API was down) is dropped — the code is already dead. */
  expiresAt: number;
}

/** Delivery of one job; `false` — dropped as expired. Exported for unit tests. */
export async function deliver(provider: SmsProvider, job: SmsJob, now = Date.now()): Promise<boolean> {
  if (now >= job.expiresAt) return false;
  await provider.send(job.phone, job.text);
  return true;
}

/**
 * SMS through a BullMQ queue (ADR-0014 «Последствия»): the request does not
 * wait for the provider, transient errors are retried.
 * ponytail: the worker runs inside the API process, like `push`; moves to backend/workers with it.
 */
@Injectable()
export class SmsService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(SmsService.name);
  private queue!: Queue<SmsJob>;
  private worker!: Worker<SmsJob>;

  constructor(
    private readonly provider: SmsProvider,
    @Inject(ENV) private readonly env: Env,
  ) {}

  onModuleInit(): void {
    const connection = bullConnection(this.env.redisUrl);
    this.queue = new Queue<SmsJob>(QUEUE, { connection });
    this.worker = new Worker<SmsJob>(
      QUEUE,
      async (job) => {
        if (!(await deliver(this.provider, job.data))) this.logger.warn('sms dropped: expired before delivery');
      },
      { connection, concurrency: 5 },
    );
    // Never the phone or the text: both are personal data.
    this.worker.on('failed', (job, e) =>
      this.logger.warn(`sms attempt ${job?.attemptsMade ?? 0} failed: ${e.message}`),
    );
  }

  async onModuleDestroy(): Promise<void> {
    await this.worker.close();
    await this.queue.close();
  }

  /** One job per text: the same text to the same phone again (a replayed request) is not sent twice. */
  async send(phone: string, text: string, ttlSec: number): Promise<void> {
    // BullMQ ids may not contain ':'; hashed so neither the phone nor the code shows in Redis keys.
    const jobId = createHash('sha256').update(`${phone}|${text}`).digest('hex').slice(0, 32);
    await this.queue.add('sms', { phone, text, expiresAt: Date.now() + ttlSec * 1000 }, { ...JOB, jobId });
  }
}
