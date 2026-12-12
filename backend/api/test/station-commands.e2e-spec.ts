import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

/** Remote Reset / UnlockConnector (spec admin-panel, partner-mode); the CSMS adapter is played by the test. */
describe('station commands (e2e)', () => {
  let app: NestExpressApplication;
  let redis: Redis;
  let prisma: PrismaService;
  let admin: string;
  let partnerA: string;
  let partnerAId: string;
  let partnerB: string;
  let onlineId: string;
  let offlineId: string;
  let connectorId: string;

  const post = (token: string, path: string) =>
    request(app.getHttpServer()).post(`/v1${path}`).set('Authorization', `Bearer ${token}`);

  /** Waits for the API's command, answers it like the adapter would; returns the command. */
  const answer = async (type: string, status: string, reason?: string) => {
    for (let i = 0; i < 100; i++) {
      const cmds = (await redis.xrange('ocpp.commands', '-', '+')).map(
        ([, f]) => JSON.parse(f[1] ?? '{}') as Record<string, unknown>,
      );
      const cmd = cmds.find((c) => c.type === type);
      if (cmd) {
        await redis.xadd('ocpp.command-results', '*', 'result', JSON.stringify({ ...cmd, status, reason }));
        return cmd;
      }
      await new Promise((r) => setTimeout(r, 50));
    }
    throw new Error(`no ${type} command`);
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    redis = app.get<Redis>(REDIS);
    prisma = app.get(PrismaService);
    await redis.set('csms:alive', 'e2e');
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    const [a, b, adm] = await Promise.all([
      prisma.user.create({ data: { phone: '+77004440001', role: 'partner' } }),
      prisma.user.create({ data: { phone: '+77004440002', role: 'partner' } }),
      prisma.user.create({ data: { phone: '+77004440003', role: 'admin' } }),
    ]);
    const station = (number: number, online: boolean) =>
      prisma.station.create({
        data: {
          number,
          name: `C${number}`,
          lat: 43.2,
          lon: 76.9,
          ocppId: `C-${number}`,
          pricePerKwh: 10_000n,
          partnerId: a.id,
          partnerRateBp: 5000,
          online,
          connectors: { create: [{ ocppConnectorId: 2, type: 'CCS2', powerKw: 60, currentType: 'DC' }] },
        },
        include: { connectors: true },
      });
    const [on, off] = await Promise.all([station(1, true), station(2, false)]);
    onlineId = on.id;
    offlineId = off.id;
    connectorId = on.connectors[0]!.id;
    partnerAId = a.id;
    const jwt = app.get(JwtService);
    partnerA = await jwt.signAsync({ sub: a.id, role: 'partner' });
    partnerB = await jwt.signAsync({ sub: b.id, role: 'partner' });
    admin = await jwt.signAsync({ sub: adm.id, role: 'admin' });
  });

  beforeEach(() => redis.del('ocpp.commands'));
  afterAll(() => app.close());

  it('partner resets own online station: Soft Reset to the adapter, station answer returned and audited', async () => {
    const [res, cmd] = await Promise.all([
      post(partnerA, `/partner/stations/${onlineId}/reset`),
      answer('Reset', 'Accepted'),
    ]);
    expect(res.status).toBe(200);
    expect(res.body).toEqual({ status: 'accepted' });
    expect(cmd).toMatchObject({ type: 'Reset', stationId: 'C-1', resetType: 'Soft' });
    const audit = await prisma.auditLog.findFirst({ where: { action: 'station.reset', entityId: onlineId } });
    expect(audit).toMatchObject({ actorId: partnerAId, after: { status: 'accepted' } });
  });

  it("another partner's station → 404, nothing sent (rule 3)", async () => {
    expect((await post(partnerB, `/partner/stations/${onlineId}/reset`).expect(404)).body.code).toBe('not_found');
    expect(await redis.xlen('ocpp.commands')).toBe(0);
  });

  it('offline station → 409 station_offline, nothing sent', async () => {
    expect((await post(partnerA, `/partner/stations/${offlineId}/reset`).expect(409)).body.code).toBe(
      'station_offline',
    );
    expect(await redis.xlen('ocpp.commands')).toBe(0);
  });

  it('admin unlock: OCPP connector id sent, station refusal returned as rejected', async () => {
    const [res, cmd] = await Promise.all([
      post(admin, `/admin/stations/${onlineId}/connectors/${connectorId}/unlock`),
      answer('UnlockConnector', 'Rejected', 'UnlockFailed'),
    ]);
    expect(res.body).toEqual({ status: 'rejected', reason: 'UnlockFailed' });
    expect(cmd).toMatchObject({ stationId: 'C-1', connectorId: 2 });
  });

  it('admin: offline station → 409, unknown connector → 404; partner on admin route → 403', async () => {
    await post(admin, `/admin/stations/${offlineId}/connectors/${connectorId}/unlock`).expect(409);
    await post(admin, `/admin/stations/${onlineId}/connectors/${crypto.randomUUID()}/unlock`).expect(404);
    await post(partnerA, `/admin/stations/${onlineId}/reset`).expect(403);
  });
});
