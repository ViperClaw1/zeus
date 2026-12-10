import { Inject, Injectable, Logger, type OnApplicationBootstrap, type OnModuleDestroy } from '@nestjs/common';
import type Redis from 'ioredis';
import { REDIS } from '../infra/infra.module';
import { parseObject, StreamConsumer } from '../infra/stream-consumer';
import { parseCommandResult } from './ocpp-commands';
import { SessionsService } from './sessions.service';

/** `ocpp.command-results` → session transitions (guarded: redelivery is harmless). */
@Injectable()
export class CommandResultsConsumer implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(CommandResultsConsumer.name);
  private readonly loop = new StreamConsumer('ocpp.command-results', 'api', (json) => this.handle(json), this.logger);

  constructor(
    @Inject(REDIS) private readonly redis: Redis,
    private readonly sessions: SessionsService,
  ) {}

  onApplicationBootstrap(): Promise<void> {
    return this.loop.start(this.redis.duplicate());
  }

  onModuleDestroy(): Promise<void> {
    return this.loop.stop();
  }

  async handle(json: string): Promise<void> {
    const raw = parseObject(json);
    const result = raw && parseCommandResult(raw);
    if (!result) return this.logger.warn(`skipped result: ${json.slice(0, 200)}`);
    await this.sessions.onCommandResult(result);
  }
}
