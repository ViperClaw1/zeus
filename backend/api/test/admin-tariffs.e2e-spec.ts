import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';

/** Spec admin-panel «Тарифы»: bulk price change, all or nothing, audited per station. */
describe('admin tariffs (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let admin: string;
  let accountant: string;
  let adminId: string;
  let ids: string[];

  const change = (body: object, token = admin) =>
    request(app.getHttpServer()).post('/v1/admin/tariffs').set('Authorization', `Bearer ${token}`).send(body);
  const prices = async () =>
    (await prisma.station.findMany({ orderBy: { number: 'asc' } })).map((s) => Number(s.pricePerKwh));

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    adminId = (await prisma.user.create({ data: { phone: '+77005590101', role: 'admin' } })).id;
    const jwt = app.get(JwtService);
    admin = await jwt.signAsync({ sub: adminId, role: 'admin' });
    accountant = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'accountant' });
    ids = [];
    for (const [number, pricePerKwh] of [
      [1, 10_000n],
      [2, 12_000n],
      [3, 15_000n],
    ] as const) {
      const data = { number, ocppId: `TAR-${number}`, name: 'Т', lat: 43.2, lon: 76.9, pricePerKwh };
      ids.push((await prisma.station.create({ data: { ...data, idleFeePerMinute: 500n } })).id);
    }
  });

  afterAll(() => app.close());

  it('refuses the whole change when one station is unknown', async () => {
    await change({ stationIds: [ids[0], crypto.randomUUID()], pricePerKwh: 20_000 }).expect(404);
    expect(await prices()).toEqual([10_000, 12_000, 15_000]);
    expect(await prisma.auditLog.count()).toBe(0);
  });

  it('changes only the chosen stations and only the price; a station already at it is not audited', async () => {
    const res = await change({ stationIds: [ids[1], ids[0]], pricePerKwh: 12_000 }).expect(200);
    expect(res.body).toHaveLength(2);
    for (const s of res.body) expect(s.tariff).toEqual({ pricePerKwh: 12_000, idleFeePerMinute: 500 });
    expect(await prices()).toEqual([12_000, 12_000, 15_000]);
    expect(await prisma.auditLog.findMany()).toMatchObject([
      {
        actorId: adminId,
        action: 'station.tariff',
        entityId: ids[0],
        before: { pricePerKwh: 10_000 },
        after: { pricePerKwh: 12_000 },
      },
    ]);
  });

  it('validation → 400; the accountant → 403', async () => {
    const ok = { stationIds: [ids[0]], pricePerKwh: 13_000 };
    for (const bad of [
      { ...ok, stationIds: [] },
      { ...ok, stationIds: [ids[0], ids[0]] },
      { ...ok, stationIds: ['1'] },
      { ...ok, pricePerKwh: 0 },
      { ...ok, pricePerKwh: 130.5 },
      { pricePerKwh: 13_000 },
    ]) {
      await change(bad).expect(400);
    }
    await change(ok, accountant).expect(403);
    expect(await prices()).toEqual([12_000, 12_000, 15_000]);
  });
});
