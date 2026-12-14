import { Test } from '@nestjs/testing';
import type { NestExpressApplication } from '@nestjs/platform-express';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

const CLIENT = '+77001110000';
const PARTNER = '+77002220000';
const CODE = '000000';

describe('auth (e2e, spec docs/specs/auth.md)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let redis: Redis;
  const http = () => request(app.getHttpServer());

  const otp = (phone: string, path = '/v1/auth/otp') => http().post(path).send({ phone });
  const verify = (phone: string, code = CODE, mode?: string) =>
    http()
      .post('/v1/auth/verify')
      .send({ phone, code, ...(mode ? { mode } : {}) });
  const login = async (phone: string, mode?: string) => {
    await otp(phone).expect(204);
    return (await verify(phone, CODE, mode).expect(200)).body as {
      accessToken: string;
      refreshToken: string;
      role: string;
    };
  };

  // A fresh app per test: per-IP throttler counters start from zero.
  beforeEach(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    redis = app.get(REDIS);
    await prisma.$executeRawUnsafe('TRUNCATE users CASCADE');
    await redis.flushdb();
    await prisma.user.create({ data: { phone: PARTNER, role: 'partner' } });
  });

  afterEach(() => app.close());

  it('GET /health → 200 without token and without /v1', async () => {
    await http().get('/health').expect(200, { status: 'ok' });
  });

  it('new number + right code → client account and tokens', async () => {
    const tokens = await login(CLIENT);
    expect(tokens.role).toBe('client');
    expect(await prisma.user.count({ where: { phone: CLIENT, role: 'client' } })).toBe(1);
  });

  it('errors are problem+json with a code; phone must be +7 / +996 with the right length', async () => {
    const res = await otp('+7700000000').expect(400);
    expect(res.headers['content-type']).toMatch(/application\/problem\+json/);
    expect(res.body).toMatchObject({ status: 400, code: 'validation_failed' });
    await verify(CLIENT, '0000').expect(400);
  });

  it('code never requested → 401 otp_expired', async () => {
    const res = await verify(CLIENT).expect(401);
    expect(res.body.code).toBe('otp_expired');
  });

  it('5 wrong codes → locked 15 min, also for new codes', async () => {
    await otp(CLIENT).expect(204);
    for (let i = 0; i < 4; i++) {
      expect((await verify(CLIENT, '111111').expect(401)).body.code).toBe('otp_invalid');
    }
    const locked = await verify(CLIENT, '111111').expect(429);
    expect(locked.body.code).toBe('otp_locked');
    expect(Number(locked.headers['retry-after'])).toBe(900);

    expect((await verify(CLIENT).expect(429)).body.code).toBe('otp_locked');
    await redis.del(`otp:resend:${CLIENT}`);
    expect((await otp(CLIENT).expect(429)).body.code).toBe('otp_locked');
  });

  it('resend only after 60 s, at most 5 SMS per hour', async () => {
    await otp(CLIENT).expect(204);
    const early = await otp(CLIENT).expect(429);
    expect(early.body.code).toBe('otp_resend_too_early');
    expect(Number(early.headers['retry-after'])).toBeGreaterThan(55);

    for (let i = 2; i <= 5; i++) {
      await redis.del(`otp:resend:${CLIENT}`);
      await otp(CLIENT).expect(204);
    }
    await redis.del(`otp:resend:${CLIENT}`);
    expect((await otp(CLIENT).expect(429)).body.code).toBe('otp_hourly_limit');
  });

  it('one mobile login: the role comes from the account; no partner OTP path, no partner mode', async () => {
    expect((await login(PARTNER)).role).toBe('partner');
    expect((await login(CLIENT)).role).toBe('client');
    expect(await prisma.user.count({ where: { phone: PARTNER, role: 'client' } })).toBe(0);

    await otp(CLIENT, '/v1/auth/partner/otp').expect(404);
    // `mode` is validated before the code: no fresh OTP needed.
    expect((await verify(CLIENT, CODE, 'partner').expect(400)).body.code).toBe('validation_failed');
  });

  it('Kyrgyz +996 numbers log in; other formats → 400', async () => {
    expect((await login('+996700123456')).role).toBe('client');
    await otp('+99670012345').expect(400);
    await otp('+9967001234567').expect(400);
  });

  it('admin mode without that role → 403 role_mismatch', async () => {
    await otp(CLIENT).expect(204);
    expect((await verify(CLIENT, CODE, 'admin').expect(403)).body.code).toBe('role_mismatch');
  });

  it('refresh rotates; reusing an old token revokes the whole chain', async () => {
    const first = await login(CLIENT);
    const second = (await http().post('/v1/auth/refresh').send({ refreshToken: first.refreshToken }).expect(200))
      .body as typeof first;
    expect(second.refreshToken).not.toBe(first.refreshToken);

    const reuse = await http().post('/v1/auth/refresh').send({ refreshToken: first.refreshToken }).expect(401);
    expect(reuse.body.code).toBe('refresh_invalid');
    await http().post('/v1/auth/refresh').send({ refreshToken: second.refreshToken }).expect(401);
  });

  it('logout revokes the refresh token', async () => {
    const tokens = await login(CLIENT);
    await http().post('/v1/auth/logout').send({ refreshToken: tokens.refreshToken }).expect(204);
    await http().post('/v1/auth/logout').send({ refreshToken: tokens.refreshToken }).expect(204);
    await http().post('/v1/auth/refresh').send({ refreshToken: tokens.refreshToken }).expect(401);
  });

  describe('admin refresh cookie (ADR-0015)', () => {
    const ADMIN = '+77003330000';
    // Supertest's own Host is a random port: pin it so `Origin` can match it.
    const post = (path: string, cookie?: string, origin = 'http://admin.test') => {
      const req = http().post(path).set('Host', 'admin.test').set('Origin', origin);
      return cookie ? req.set('Cookie', cookie) : req;
    };
    const cookieOf = (res: request.Response) => {
      const header = ([] as string[]).concat(res.headers['set-cookie'] ?? []).find((c) => c.startsWith('zeus_rt='));
      expect(header).toBeDefined();
      return header!;
    };
    const loginAdmin = async () => {
      await prisma.user.create({ data: { phone: ADMIN, role: 'admin' } });
      await otp(ADMIN).expect(204);
      return verify(ADMIN, CODE, 'admin').expect(200);
    };

    it('verify admin → httpOnly cookie, refreshToken null', async () => {
      const res = await loginAdmin();
      expect(res.body).toMatchObject({ refreshToken: null, role: 'admin' });
      const cookie = cookieOf(res);
      expect(cookie).toMatch(/^zeus_rt=[\w-]{20,};/);
      for (const attr of ['Max-Age=2592000', 'Path=/v1/auth', 'HttpOnly', 'Secure', 'SameSite=Strict']) {
        expect(cookie).toContain(attr);
      }
    });

    it('refresh by cookie rotates; reusing the old cookie revokes the chain', async () => {
      const first = cookieOf(await loginAdmin()).split(';')[0]!;
      const res = await post('/v1/auth/refresh', first).expect(200);
      expect(res.body).toMatchObject({ refreshToken: null, role: 'admin' });
      const second = cookieOf(res).split(';')[0]!;
      expect(second).not.toBe(first);

      expect((await post('/v1/auth/refresh', first).expect(401)).body.code).toBe('refresh_invalid');
      await post('/v1/auth/refresh', second).expect(401);
    });

    it('no body and no cookie → 401; foreign Origin → 403', async () => {
      expect((await post('/v1/auth/refresh').expect(401)).body.code).toBe('refresh_invalid');
      const cookie = cookieOf(await loginAdmin()).split(';')[0]!;
      const res = await post('/v1/auth/refresh', cookie, 'https://evil.test').expect(403);
      expect(res.body.code).toBe('origin_forbidden');
      await http().post('/v1/auth/refresh').set('Cookie', cookie).expect(403);
      await post('/v1/auth/refresh', cookie).expect(200); // the token survived the rejected attempts
    });

    it('logout by cookie revokes the token and clears the cookie', async () => {
      const cookie = cookieOf(await loginAdmin()).split(';')[0]!;
      const res = await post('/v1/auth/logout', cookie).expect(204);
      expect(cookieOf(res)).toMatch(/^zeus_rt=;.*Max-Age=0/);
      await post('/v1/auth/refresh', cookie).expect(401);
    });

    it('client and partner logins set no cookie', async () => {
      for (const res of [await verifyFresh(CLIENT), await verifyFresh(PARTNER)]) {
        expect(typeof res.body.refreshToken).toBe('string');
        expect(res.headers['set-cookie']).toBeUndefined();
      }
    });

    const verifyFresh = async (phone: string, mode?: string) => {
      await otp(phone).expect(204);
      return verify(phone, CODE, mode).expect(200);
    };
  });

  it('DELETE /me: 401 without token, 403 for partner, client account deleted', async () => {
    await http().delete('/v1/me').expect(401);

    const partner = await login(PARTNER);
    const forbidden = await http().delete('/v1/me').set('Authorization', `Bearer ${partner.accessToken}`).expect(403);
    expect(forbidden.body.code).toBe('role_mismatch');

    const client = await login(CLIENT);
    const station = await prisma.station.create({
      data: {
        number: 9001,
        name: 'auth',
        lat: 43,
        lon: 77,
        ocppId: 'AUTH-1',
        pricePerKwh: 10_000n,
        connectors: { create: { ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 } },
      },
      include: { connectors: true },
    });
    const userId = (await prisma.user.findFirstOrThrow({ where: { phone: CLIENT } })).id;
    const session = await prisma.chargingSession.create({
      data: {
        userId,
        stationId: station.id,
        connectorId: station.connectors[0]!.id,
        idempotencyKey: 'k1',
        idTag: 'T1',
        limitAmount: 100_000n,
      },
    });
    await http().delete('/v1/me').set('Authorization', `Bearer ${client.accessToken}`).expect(204);
    expect(await prisma.user.count({ where: { phone: CLIENT } })).toBe(0);
    // Charging history outlives the account (station/partner reports).
    expect(await prisma.chargingSession.findUniqueOrThrow({ where: { id: session.id } })).toMatchObject({
      userId: null,
    });
    await prisma.station.delete({ where: { id: station.id } }).catch(() => undefined);
    await http().post('/v1/auth/refresh').send({ refreshToken: client.refreshToken }).expect(401);
  });

  it('tampered access token → 401', async () => {
    const { accessToken } = await login(CLIENT);
    await http().delete('/v1/me').set('Authorization', `Bearer ${accessToken}x`).expect(401);
  });
});
