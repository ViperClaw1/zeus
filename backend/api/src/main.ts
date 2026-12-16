import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { AppModule } from './app.module';
import { configureApp } from './app.setup';
import { initSentry, SentryLogger } from './common/sentry';

async function bootstrap(): Promise<void> {
  // Before the app: errors during startup are reported too. No SENTRY_DSN → off.
  const sentry = initSentry('api', process.env);
  const app = await NestFactory.create<NestExpressApplication>(AppModule, sentry ? { logger: new SentryLogger() } : {});
  const env = configureApp(app);
  await app.listen(env.port);
}

void bootstrap();
