import { ValidationPipe } from '@nestjs/common';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { ProblemFilter } from './common/problem';
import { ENV, Env } from './config/env';

/** Shared by main.ts and e2e tests, so tests run the real HTTP pipeline. */
export function configureApp(app: NestExpressApplication): Env {
  const env = app.get<Env>(ENV);
  app.setGlobalPrefix('v1', { exclude: ['health'] });
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, forbidNonWhitelisted: true }));
  app.useGlobalFilters(new ProblemFilter());
  // Behind Caddy in the compose network: real client IP for per-IP limits.
  app.set('trust proxy', 'loopback, uniquelocal');
  // credentials: the admin's refresh cookie in dev, where admin and API are on different origins (ADR-0015).
  if (env.corsOrigins.length) app.enableCors({ origin: env.corsOrigins, credentials: true });
  app.enableShutdownHooks();
  return env;
}
