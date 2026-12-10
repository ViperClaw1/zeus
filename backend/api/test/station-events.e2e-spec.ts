import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

describe('ocpp.events → stations (e2e, ADR-0012)', () => {
  let app: NestExpressApplication;
  let redis: Redis;
  let token: string;
  let stationId: string;
  let prisma: PrismaService;
  let n = 0;
  const publish = (e: object) =>
    redis.xadd(
      'ocpp.events',
      '*',
      'event',
      JSON.stringify({ eventId: `e${n++}`, occurredAt: new Date().toISOString(), stationId: 'SIM-E2E', ...e }),
    );
  const station = async () =>
    (
      await request(app.getHttpServer())
        .get(`/v1/stations/${stationId}`)
        .set('Authorization', `Bearer ${token}`)
        .expect(200)
    ).body as { online: boolean; connectors: { status: string }[] };
  const eventually = async (check: (s: Awaited<ReturnType<typeof station>>) => boolean) => {
    for (let i = 0; i < 50; i++) {
      if (check(await station())) return;
      await new Promise((r) => setTimeout(r, 100));
    }
    throw new Error(`state not reached: ${JSON.stringify(await station())}`);
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    redis = moduleRef.get(REDIS);
    await redis.flushdb();
    await app.init();
    await app.get<Redis>(REDIS).set('csms:alive', 'e2e'); // adapter heartbeat
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations CASCADE');
    token = await app.get(JwtService).signAsync({ sub: crypto.randomUUID(), role: 'client' });
    stationId = (
      await prisma.station.create({
        data: {
          number: 99,
          name: 'E2E',
          lat: 43.2,
          lon: 76.9,
          ocppId: 'SIM-E2E',
          pricePerKwh: 10_000n,
          connectors: { create: [{ ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 }] },
        },
      })
    ).id;
  });

  afterAll(() => app.close());

  it('connect + Available → online, available; Faulted → faulted; disconnect → offline', async () => {
    await publish({ type: 'StationConnected' });
    await publish({ type: 'ConnectorStatusChanged', connectorId: 1, status: 'Available', errorCode: 'NoError' });
    await eventually((s) => s.online && s.connectors[0]?.status === 'available');

    await publish({
      type: 'ConnectorStatusChanged',
      connectorId: 1,
      status: 'Faulted',
      errorCode: 'OtherError',
      vendorErrorCode: '612',
    });
    await eventually((s) => s.connectors[0]?.status === 'faulted');

    await publish({ type: 'StationDisconnected' });
    await eventually((s) => !s.online && s.connectors[0]?.status === 'offline');
  });

  it('offline_since: set on going offline, cleared on connect, set anew on the next drop', async () => {
    const since = async () => (await prisma.station.findUniqueOrThrow({ where: { id: stationId } })).offlineSince;
    const first = await since();
    expect(first).toBeInstanceOf(Date);
    await publish({ type: 'StationDisconnected' });
    await publish({ type: 'StationConnected' });
    await eventually((s) => s.online);
    expect(await since()).toBeNull();
    await publish({ type: 'StationDisconnected' });
    await eventually((s) => !s.online);
    const again = await since();
    await publish({ type: 'StationDisconnected' });
    await publish({ type: 'StationConnected' });
    await eventually((s) => s.online);
    expect(again!.getTime()).toBeGreaterThan(first!.getTime());
  });
});
