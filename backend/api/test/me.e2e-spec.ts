import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';

/** GET /me: the profile header — own phone and role, any role. */
describe('/me (e2e)', () => {
  let app: NestExpressApplication;
  let jwt: JwtService;
  const http = () => request(app.getHttpServer());

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    jwt = app.get(JwtService);
    await app.get(PrismaService).$executeRawUnsafe('TRUNCATE stations, users CASCADE');
  });

  afterAll(() => app.close());

  it('returns own phone and role for client and partner', async () => {
    const prisma = app.get(PrismaService);
    for (const [phone, role] of [
      ['+77005580001', 'client'],
      ['+996700558002', 'partner'],
    ] as const) {
      const { id } = await prisma.user.create({ data: { phone, role } });
      const token = await jwt.signAsync({ sub: id, role });
      const { body } = await http().get('/v1/me').set('Authorization', `Bearer ${token}`).expect(200);
      expect(body).toEqual({ id, phone, role });
    }
  });

  it('no token or a deleted account → 401', async () => {
    await http().get('/v1/me').expect(401);
    const token = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'client' });
    await http().get('/v1/me').set('Authorization', `Bearer ${token}`).expect(401);
  });
});
