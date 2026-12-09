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
    await Promise.all([station(1, a!.id), station(2, a!.id), station(3, b!.id), station(4, null)]);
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

  it('client → 403 role_mismatch, no token → 401', async () => {
    expect((await get(client).expect(403)).body.code).toBe('role_mismatch');
    await request(app.getHttpServer()).get('/v1/partner/stations').expect(401);
  });
});
