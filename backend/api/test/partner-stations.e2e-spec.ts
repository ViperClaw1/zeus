import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

/** CLAUDE.md rule 3: a partner never sees another partner's stations. */
describe('partner stations isolation (e2e, spec docs/specs/partner-mode.md)', () => {
  let app: NestExpressApplication;
  let tokenA: string;
  let tokenB: string;
  let client: string;
  let own: string;
  let foreign: string;
  const at = (token: string, path: string) =>
    request(app.getHttpServer()).get(`/v1/partner/stations/${path}`).set('Authorization', `Bearer ${token}`);
  const get = (token: string) =>
    request(app.getHttpServer()).get('/v1/partner/stations').set('Authorization', `Bearer ${token}`);

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    await app.get<Redis>(REDIS).set('csms:alive', 'e2e');
    const prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    const [a, b] = await Promise.all(
      ['+77003330001', '+77003330002'].map((phone) => prisma.user.create({ data: { phone, role: 'partner' } })),
    );
    const station = (number: number, partnerId: string | null) =>
      prisma.station.create({
        data: {
          number,
          name: `S${number}`,
          lat: 43.2,
          lon: 76.9,
          ocppId: `P-${number}`,
          pricePerKwh: 10_000n,
          partnerId,
        },
      });
    const [s1, , s3] = await Promise.all([station(1, a!.id), station(2, a!.id), station(3, b!.id), station(4, null)]);
    own = s1.id;
    foreign = s3.id;
    const connector = await prisma.connector.create({
      data: { stationId: own, ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 },
    });
    const driver = await prisma.user.create({ data: { phone: '+77003330009', role: 'client' } });
    await prisma.chargingSession.createMany({
      data: [1, 2, 3].map((i) => ({
        stationId: own,
        connectorId: connector.id,
        userId: driver.id,
        idempotencyKey: crypto.randomUUID(),
        idTag: `T${i}`,
        status: 'completed' as const,
        energyWh: i * 1000,
        limitEnergyWh: 10_000,
        startedAt: new Date(Date.UTC(2026, 11, i)),
      })),
    });
    const jwt = app.get(JwtService);
    tokenA = await jwt.signAsync({ sub: a!.id, role: 'partner' });
    tokenB = await jwt.signAsync({ sub: b!.id, role: 'partner' });
    client = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'client' });
  });

  afterAll(() => app.close());

  it('each partner sees only own stations', async () => {
    const names = async (token: string) =>
      ((await get(token).expect(200)).body as { name: string }[]).map((s) => s.name);
    expect(await names(tokenA)).toEqual(['S1', 'S2']);
    expect(await names(tokenB)).toEqual(['S3']);
  });

  it('card: own station 200 with connectors and tariff, foreign → 404', async () => {
    const card = (await at(tokenA, own).expect(200)).body as { name: string; tariff: unknown; connectors: unknown[] };
    expect(card).toMatchObject({ name: 'S1', tariff: { pricePerKwh: 10_000 } });
    expect(card.connectors).toHaveLength(1);
    expect((await at(tokenA, foreign).expect(404)).body.code).toBe('not_found');
    await at(tokenB, own).expect(404);
  });

  it('sessions: own station newest first, no client data, paged; foreign → 404', async () => {
    const page = (await at(tokenA, `${own}/sessions`).expect(200)).body as {
      items: Record<string, unknown>[];
      nextCursor: string | null;
    };
    expect(page.items.map((s) => s.energyWh)).toEqual([3000, 2000, 1000]);
    expect(page.nextCursor).toBeNull();
    expect(page.items[0]).not.toHaveProperty('userId');
    expect(page.items[0]).toMatchObject({ stationId: own, receiptUrl: null });
    await at(tokenB, `${own}/sessions`).expect(404);
    await at(tokenA, `${own}/sessions?cursor=nope`).expect(400);
  });

  it('client → 403 role_mismatch, no token → 401', async () => {
    expect((await get(client).expect(403)).body.code).toBe('role_mismatch');
    await request(app.getHttpServer()).get('/v1/partner/stations').expect(401);
  });
});
