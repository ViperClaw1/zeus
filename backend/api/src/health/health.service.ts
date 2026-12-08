import { Inject, Injectable } from '@nestjs/common';
import type Redis from 'ioredis';
import { HealthRepository } from './health.repository';
import { REDIS } from '../infra/infra.module';

@Injectable()
export class HealthService {
  constructor(
    private readonly db: HealthRepository,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  /** Throws if Postgres or Redis is unreachable. */
  async ping(): Promise<void> {
    await Promise.all([this.db.ping(), this.redis.ping()]);
  }
}
