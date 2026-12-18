import 'reflect-metadata';
import { createServer } from 'node:http';
import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { AppModule } from './app.module';
import { configureApp } from './app.setup';
import { initSentry, SentryLogger } from './common/sentry';
import { MetricsService } from './health/metrics.service';

const METRICS_PORT = 9464;

async function bootstrap(): Promise<void> {
  // Before the app: errors during startup are reported too. No SENTRY_DSN → off.
  const sentry = initSentry('api', process.env);
  const app = await NestFactory.create<NestExpressApplication>(AppModule, sentry ? { logger: new SentryLogger() } : {});
  const env = configureApp(app);
  await app.listen(env.port);
  serveMetrics(app.get(MetricsService));
}

/** Prometheus scrapes api:9464 inside the compose network; Caddy only routes :3000. */
function serveMetrics(metrics: MetricsService): void {
  createServer((req, res) => {
    if (req.url !== '/metrics') return void res.writeHead(404).end();
    metrics.render().then(
      (body) => res.writeHead(200, { 'content-type': 'text/plain; version=0.0.4' }).end(body),
      () => res.writeHead(503).end(),
    );
  }).listen(METRICS_PORT);
}

void bootstrap();
