import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

describe('stations (e2e, spec docs/specs/stations-map.md)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let token: string;
  let stationId: string;
  const get = (path: string) => request(app.getHttpServer()).get(path).set('Authorization', `Bearer ${token}`);

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    await app.get<Redis>(REDIS).set('csms:alive', 'e2e'); // adapter heartbeat
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations CASCADE');
    token = await app.get(JwtService).signAsync({ sub: crypto.randomUUID(), role: 'client' });
    const station = await prisma.station.create({
      data: {
        number: 24,
        name: 'Манаса',
        lat: 43.23,
        lon: 76.9,
        ocppId: 'SIM-1',
        online: true,
        pricePerKwh: 12_000n,
        connectors: {
          create: [
            { ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60, status: 'available' },
            { ocppConnectorId: 2, type: 'TYPE2', currentType: 'AC', powerKw: 22, status: 'charging' },
          ],
        },
      },
    });
    stationId = station.id;
  });

  afterAll(() => app.close());

  it('GET /stations without token → 401', async () => {
    await request(app.getHttpServer()).get('/v1/stations').expect(401);
  });

  it('GET /stations → summaries', async () => {
    const res = await get('/v1/stations').expect(200);
    expect(res.body).toEqual([
      {
        id: stationId,
        number: 'ZEUS #24',
        name: 'Манаса',
        lat: 43.23,
        lon: 76.9,
        online: true,
        enabled: true,
        maxPowerKw: 60,
        availableConnectors: 1,
        totalConnectors: 2,
        connectors: [
          expect.objectContaining({
            ocppConnectorId: 1,
            type: 'CCS2',
            currentType: 'DC',
            powerKw: 60,
            status: 'available',
          }),
          expect.objectContaining({ ocppConnectorId: 2, type: 'TYPE2', currentType: 'AC', status: 'charging' }),
        ],
      },
    ]);
  });

  it('GET /stations/{id} → card with connectors and tariff', async () => {
    const res = await get(`/v1/stations/${stationId}`).expect(200);
    expect(res.body.tariff).toEqual({ pricePerKwh: 12_000 });
    expect(res.body.connectors).toHaveLength(2);
    expect(res.body.connectors[0]).toMatchObject({ ocppConnectorId: 1, type: 'CCS2', status: 'available' });
  });

  it('no CSMS heartbeat for 2 min → station offline, nothing free', async () => {
    const redis = app.get<Redis>(REDIS);
    await redis.del('csms:alive');
    const [s] = (await get('/v1/stations').expect(200)).body as { online: boolean; availableConnectors: number }[];
    expect(s).toMatchObject({ online: false, availableConnectors: 0 });
    await redis.set('csms:alive', 'e2e');
  });

  it('unknown id → 404, malformed id → 400', async () => {
    expect((await get(`/v1/stations/${crypto.randomUUID()}`).expect(404)).body.code).toBe('not_found');
    await get('/v1/stations/not-a-uuid').expect(400);
  });
});
