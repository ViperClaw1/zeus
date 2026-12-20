import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type { Role } from '@prisma/client';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

describe('cameras (e2e, spec cameras)', () => {
  let app: NestExpressApplication;
  let redis: Redis;
  let gate: string;
  let yard: string;
  const tokens = {} as Record<Role, string>;

  const as = (role: Role, method: 'get' | 'post', path: string) =>
    request(app.getHttpServer())[method](`/v1/admin/cameras${path}`).set('Authorization', `Bearer ${tokens[role]}`);
  /** As MediaMTX 1.22 sends it. */
  const ask = (over: object) =>
    request(app.getHttpServer())
      .post('/v1/internal/media-auth')
      .send({
        ip: '10.0.0.1',
        user: '',
        password: '',
        token: '',
        action: 'read',
        path: gate,
        protocol: 'webrtc',
        ...over,
      });
  const issue = async (id: string) =>
    (await as('admin', 'post', `/${id}/stream-token`).expect(200)).body as { token: string; expiresAt: string };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    redis = app.get(REDIS);
    const prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    const station = { name: 'S', lat: 43.2, lon: 76.9, pricePerKwh: 12_000n };
    const second = await prisma.station.create({ data: { ...station, number: 32, ocppId: 'CAM-32' } });
    const first = await prisma.station.create({ data: { ...station, number: 31, ocppId: 'CAM-31' } });
    yard = (await prisma.camera.create({ data: { stationId: second.id, name: 'Двор' } })).id;
    gate = (await prisma.camera.create({ data: { stationId: first.id, name: 'Въезд' } })).id;
    for (const role of ['admin', 'accountant', 'partner', 'client'] as const) {
      tokens[role] = await app.get(JwtService).signAsync({ sub: crypto.randomUUID(), role });
    }
  });

  afterAll(() => app.close());

  it('list: by station number; no sources or other internals', async () => {
    const { body } = await as('admin', 'get', '').expect(200);
    expect(body).toEqual([
      { id: gate, stationId: expect.any(String), name: 'Въезд' },
      { id: yard, stationId: expect.any(String), name: 'Двор' },
    ]);
  });

  it('only the admin: accountant, partner and client → 403; unknown camera → 404', async () => {
    for (const role of ['accountant', 'partner', 'client'] as const) {
      await as(role, 'get', '').expect(403);
      await as(role, 'post', `/${gate}/stream-token`).expect(403);
    }
    await as('admin', 'post', `/${crypto.randomUUID()}/stream-token`).expect(404);
  });

  it('the token opens its camera for a minute: header or query, more than once', async () => {
    const { token, expiresAt } = await issue(gate);
    expect(Date.parse(expiresAt) - Date.now()).toBeGreaterThan(50_000);
    await ask({ token }).expect(204);
    await ask({ token, protocol: 'hls' }).expect(204);
    await ask({ query: `cookieCheck=1&token=${token}` }).expect(204);
    const [key] = await redis.keys(`media:token:${token}`);
    expect(await redis.ttl(key!)).toBeLessThanOrEqual(60);
    await redis.del(key!); // expired
    await ask({ token }).expect(401);
  });

  it('refused: no token, wrong token, another camera, anything but reading, garbage', async () => {
    const { token } = await issue(gate);
    await ask({}).expect(401);
    await ask({ token: 'x' }).expect(401);
    await ask({ token: tokens.admin }).expect(401); // an access token is not a stream token
    await ask({ token, path: yard }).expect(401);
    for (const action of ['publish', 'playback', 'api', 'metrics', 'pprof']) await ask({ token, action }).expect(401);
    await ask({ token: { a: 1 }, query: ['token'], path: undefined }).expect(401);
    await request(app.getHttpServer()).post('/v1/internal/media-auth').expect(401);
  });

  it('a stream token is not an access token', async () => {
    const { token } = await issue(gate);
    await request(app.getHttpServer()).get('/v1/admin/cameras').set('Authorization', `Bearer ${token}`).expect(401);
  });
});
