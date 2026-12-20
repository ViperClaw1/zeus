import { randomBytes } from 'node:crypto';
import { HttpStatus, Inject, Injectable } from '@nestjs/common';
import type Redis from 'ioredis';
import { ProblemException } from '../common/problem';
import { REDIS } from '../infra/infra.module';
import { CamerasRepository } from './cameras.repository';

/** OpenAPI `Camera`. */
export interface CameraView {
  id: string;
  stationId: string;
  name: string;
}

/** OpenAPI `StreamToken`. */
export interface StreamToken {
  token: string;
  expiresAt: string;
}

/** Enough to connect: MediaMTX asks only when a viewer joins, a running stream outlives its token. */
export const STREAM_TOKEN_TTL_S = 60;
const key = (token: string) => `media:token:${token}`;

@Injectable()
export class CamerasService {
  constructor(
    private readonly repo: CamerasRepository,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  async list(): Promise<CameraView[]> {
    return (await this.repo.list()).map(({ id, stationId, name }) => ({ id, stationId, name }));
  }

  /** Opaque, not a JWT: it can never pass for an access token. Opens one camera. */
  async streamToken(cameraId: string): Promise<StreamToken> {
    if (!(await this.repo.exists(cameraId))) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    const token = randomBytes(32).toString('base64url');
    await this.redis.set(key(token), cameraId, 'EX', STREAM_TOKEN_TTL_S);
    return { token, expiresAt: new Date(Date.now() + STREAM_TOKEN_TTL_S * 1000).toISOString() };
  }

  /**
   * MediaMTX `authHTTPAddress`: may this viewer join? Only reading, only the
   * camera of the token. The token is a Bearer header, or `?token=` for players
   * that cannot set headers. Reusable while it lives: one join asks several times.
   */
  async allowed(request: unknown): Promise<boolean> {
    const { action, path, token, query } = (request ?? {}) as Record<string, unknown>;
    if (action !== 'read' || typeof path !== 'string') return false;
    const given =
      typeof token === 'string' && token
        ? token
        : new URLSearchParams(typeof query === 'string' ? query : '').get('token');
    return !!given && (await this.redis.get(key(given))) === path;
  }
}
