import type { AddressInfo } from 'node:net';
import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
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
  const connect = (path = '/v1/ws/stations') => {
    const ws = new WebSocket(url.replace('/v1/ws/stations', path));
    const messages: {
      type: string;
      station?: { id: string; online: boolean; availableConnectors: number };
      session?: { id: string; energyWh: number; cost: number; status: string };
    }[] = [];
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
    return { ws, opened, closed, next, messages };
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

  describe('/v1/ws/sessions/{id}', () => {
    let sessionId: string;
    let owner: string;
    let stranger: string;

    beforeAll(async () => {
      const prisma = app.get(PrismaService);
      const user = await prisma.user.create({ data: { phone: '+77005550101', role: 'client' } });
      const connectorId = (await prisma.connector.findFirstOrThrow({ where: { stationId } })).id;
      sessionId = (
        await prisma.chargingSession.create({
          data: {
            userId: user.id,
            stationId,
            connectorId,
            activeConnectorId: connectorId,
            status: 'charging',
            idempotencyKey: 'ws',
            idTag: 'WSTAG',
            limitEnergyWh: 50_000,
            ocppTransactionId: 901,
            meterStartWh: 0,
            pricePerKwh: 10_000n,
            holdAmount: 500_000n,
          },
        })
      ).id;
      const jwt = app.get(JwtService);
      owner = await jwt.signAsync({ sub: user.id, role: 'client' });
      stranger = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'client' });
    });

    it('not the owner → 4403', async () => {
      const c = connect(`/v1/ws/sessions/${sessionId}`);
      await c.opened;
      c.ws.send(JSON.stringify({ type: 'auth', token: stranger }));
      expect(await c.closed).toBe(4403);
    });

    it('owner: MeterValues → session.update with energy and cost', async () => {
      const c = connect(`/v1/ws/sessions/${sessionId}`);
      await c.opened;
      c.ws.send(JSON.stringify({ type: 'auth', token: owner }));
      await c.next('ready');
      await redis.xadd(
        'ocpp.events',
        '*',
        'event',
        JSON.stringify({
          eventId: 'wsm1',
          type: 'MeterValuesReceived',
          stationId: 'WS-E2E',
          occurredAt: new Date().toISOString(),
          connectorId: 1,
          transactionId: 901,
          energyWh: 2_000,
        }),
      );
      const msg = await c.next('session.update', (m) => m.session?.energyWh === 2_000);
      expect(msg.session).toMatchObject({ id: sessionId, status: 'charging', cost: 20_000 });
      c.ws.close();
    });
  });

  it('Kaspi pay → wallet.changed on the owner’s /ws/stations only', async () => {
    const user = await app.get(PrismaService).user.create({ data: { phone: '+77005550102', role: 'client' } });
    const owner = connect();
    const stranger = connect();
    await Promise.all([owner.opened, stranger.opened]);
    const ownerToken = await app.get(JwtService).signAsync({ sub: user.id, role: 'client' });
    owner.ws.send(JSON.stringify({ type: 'auth', token: ownerToken }));
    stranger.ws.send(JSON.stringify({ type: 'auth', token }));
    await Promise.all([owner.next('ready'), stranger.next('ready')]);
    await request(app.getHttpServer())
      .get('/v1/payments/kaspi')
      .query({
        command: 'pay',
        txn_id: String(Date.now()),
        account: '77005550102',
        sum: '500.00',
        txn_date: '20261226120000',
      })
      .expect(200);
    expect(await owner.next('wallet.changed')).toEqual({ type: 'wallet.changed' });
    const { body } = await request(app.getHttpServer())
      .get('/v1/wallet')
      .set('Authorization', `Bearer ${ownerToken}`)
      .expect(200);
    expect(body).toEqual({ balance: 50_000 }); // posted before the hint
    expect(stranger.messages.map((m) => m.type)).not.toContain('wallet.changed');
    owner.ws.close();
    stranger.ws.close();
  });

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
