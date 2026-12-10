import type { AddressInfo } from 'node:net';
import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import { WebSocket } from 'ws';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

describe('WS /v1/ws/stations (e2e, spec stations-map)', () => {
  let app: NestExpressApplication;
  let redis: Redis;
  let url: string;
  let token: string;
  let stationId: string;

  /** Messages and close code, collected as they come. */
  const connect = () => {
    const ws = new WebSocket(url);
    const messages: { type: string; station?: { id: string; online: boolean; availableConnectors: number } }[] = [];
    const closed = new Promise<number>((r) => ws.on('close', (code) => r(code)));
    ws.on('message', (d) => messages.push(JSON.parse(String(d)) as (typeof messages)[number]));
    const opened = new Promise((r) => ws.on('open', r));
    const next = async (type: string, match: (m: (typeof messages)[number]) => boolean = () => true) => {
      for (let i = 0; i < 50; i++) {
        const m = messages.find((x) => x.type === type && match(x));
        if (m) return m;
        await new Promise((r) => setTimeout(r, 100));
      }
      throw new Error(`no ${type}`);
    };
    return { ws, opened, closed, next };
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    redis = moduleRef.get(REDIS);
    await redis.flushdb();
    await app.listen(0);
    url = `ws://localhost:${(app.getHttpServer().address() as AddressInfo).port}/v1/ws/stations`;
    token = await app.get(JwtService).signAsync({ sub: crypto.randomUUID(), role: 'client' });
    const prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    stationId = (
      await prisma.station.create({
        data: {
          number: 97,
          name: 'WS',
          lat: 43.2,
          lon: 76.9,
          ocppId: 'WS-E2E',
          pricePerKwh: 10_000n,
          connectors: { create: [{ ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 }] },
        },
      })
    ).id;
    await redis.set('csms:alive', '1');
  });

  afterAll(() => app.close());

  it('bad token → close 4401', async () => {
    const c = connect();
    await c.opened;
    c.ws.send(JSON.stringify({ type: 'auth', token: 'nope' }));
    expect(await c.closed).toBe(4401);
  });

  it('other paths are refused', async () => {
    const ws = new WebSocket(url.replace('/stations', '/other'));
    await expect(new Promise((ok, fail) => ws.on('open', ok).on('error', fail))).rejects.toThrow();
  });

  it('auth → ready; connector status from ocpp.events → station.status with the summary', async () => {
    const c = connect();
    await c.opened;
    c.ws.send(JSON.stringify({ type: 'auth', token }));
    await c.next('ready');
    const event = { eventId: 'ws1', occurredAt: new Date().toISOString(), stationId: 'WS-E2E' };
    await redis.xadd('ocpp.events', '*', 'event', JSON.stringify({ ...event, type: 'StationConnected' }));
    await redis.xadd(
      'ocpp.events',
      '*',
      'event',
      JSON.stringify({
        ...event,
        eventId: 'ws2',
        type: 'ConnectorStatusChanged',
        connectorId: 1,
        status: 'Available',
        errorCode: 'NoError',
      }),
    );
    const msg = await c.next('station.status', (m) => m.station?.availableConnectors === 1);
    expect(msg.station).toMatchObject({ id: stationId, online: true });
    c.ws.close();
  });
});
