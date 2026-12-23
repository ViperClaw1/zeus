import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

const input = (over: object = {}) => ({
  stationNo: 24,
  name: 'Манаса',
  address: 'пр. Манаса, 101',
  lat: 43.23,
  lon: 76.9,
  ocppId: 'ADM-24',
  enabled: true,
  tariff: { pricePerKwh: 12_000 },
  connectors: [
    { ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 },
    { ocppConnectorId: 2, type: 'TYPE2', currentType: 'AC', powerKw: 22 },
  ],
  ...over,
});

describe('admin stations CRUD (e2e, spec docs/specs/admin-panel.md)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let admin: string;
  let adminId: string;
  let partnerId: string;
  let client: string;
  const http = () => request(app.getHttpServer());
  const as = (token: string) => ({
    get: (p: string) => http().get(`/v1/admin/stations${p}`).set('Authorization', `Bearer ${token}`),
    post: (body: object) => http().post('/v1/admin/stations').set('Authorization', `Bearer ${token}`).send(body),
    put: (id: string, body: object) =>
      http().put(`/v1/admin/stations/${id}`).set('Authorization', `Bearer ${token}`).send(body),
  });

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    await app.get<Redis>(REDIS).set('csms:alive', 'e2e');
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    adminId = (await prisma.user.create({ data: { phone: '+77004440001', role: 'admin' } })).id;
    partnerId = (
      await prisma.user.create({ data: { phone: '+77004440002', role: 'partner', name: 'ОсОО «Энерджи Плюс»' } })
    ).id;
    const jwt = app.get(JwtService);
    admin = await jwt.signAsync({ sub: adminId, role: 'admin' });
    client = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'client' });
  });

  afterAll(() => app.close());

  it('create → list → get; audit has after', async () => {
    const created = (
      await as(admin)
        .post(input({ partnerId, partnerRateBp: 7000 }))
        .expect(201)
    ).body;
    expect(created).toMatchObject({
      stationNo: 24,
      number: 'ZEUS #24',
      ocppId: 'ADM-24',
      partnerId,
      partnerName: 'ОсОО «Энерджи Плюс»',
      partnerRateBp: 7000,
      enabled: true,
      activeSessions: [],
      tariff: { pricePerKwh: 12_000 },
      totalConnectors: 2,
    });
    expect((await as(admin).get('').expect(200)).body).toHaveLength(1);
    expect((await as(admin).get(`/${created.id}`).expect(200)).body.connectors).toHaveLength(2);
    const audit = await prisma.auditLog.findMany({ where: { entityId: created.id } });
    expect(audit).toMatchObject([{ actorId: adminId, action: 'station.create', before: null }]);
  });

  it('update replaces connectors by ocppConnectorId, keeps CSMS status; audit before/after', async () => {
    const { id } = await prisma.station.findUniqueOrThrow({ where: { number: 24 } });
    await prisma.connector.updateMany({ where: { stationId: id, ocppConnectorId: 1 }, data: { status: 'charging' } });
    const body = input({
      name: 'Манаса 2',
      tariff: { pricePerKwh: 15_000, idleFeePerMinute: 500 },
      connectors: [
        { ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 120 },
        { ocppConnectorId: 3, type: 'GBT', currentType: 'DC', powerKw: 60 },
      ],
    });
    const updated = (await as(admin).put(id, body).expect(200)).body;
    expect(updated.tariff).toEqual({ pricePerKwh: 15_000, idleFeePerMinute: 500 });
    expect(updated.partnerId).toBeNull();
    expect(updated.partnerRateBp).toBeNull();
    expect(updated.connectors).toMatchObject([
      { ocppConnectorId: 1, powerKw: 120, status: 'offline' }, // station not online yet
      { ocppConnectorId: 3, type: 'GBT' },
    ]);
    const c1 = await prisma.connector.findFirstOrThrow({ where: { stationId: id, ocppConnectorId: 1 } });
    expect(c1.status).toBe('charging');
    const [log] = await prisma.auditLog.findMany({ where: { entityId: id, action: 'station.update' } });
    expect(log?.before).toMatchObject({ name: 'Манаса' });
    expect(log?.after).toMatchObject({ name: 'Манаса 2' });
  });

  it('a saved station → the adapter is asked for its state; another ocppId is not online by the old one', async () => {
    const redis = app.get<Redis>(REDIS);
    const last = async () => {
      const [entry] = await redis.xrevrange('ocpp.commands', '+', '-', 'COUNT', 1);
      return JSON.parse(entry![1][1]!) as { type: string; stationId: string };
    };
    const body = { stationNo: 41, ocppId: 'LINK-A' };
    const { id } = (await as(admin).post(input(body)).expect(201)).body;
    expect(await last()).toMatchObject({ type: 'ResendState', stationId: 'LINK-A' });

    await prisma.station.update({ where: { id }, data: { online: true } });
    expect((await as(admin).put(id, input(body)).expect(200)).body.online).toBe(true);
    const moved = (
      await as(admin)
        .put(id, input({ ...body, ocppId: 'LINK-B' }))
        .expect(200)
    ).body;
    expect(moved.online).toBe(false);
    expect(await last()).toMatchObject({ type: 'ResendState', stationId: 'LINK-B' });
    await prisma.station.delete({ where: { id } });
  });

  it('barrierPhones: null without a barrier, [] number later, list; the client card shows them', async () => {
    const base = { stationNo: 40, ocppId: 'BAR-40' };
    const { id, barrierPhones } = (await as(admin).post(input(base)).expect(201)).body;
    expect(barrierPhones).toBeNull();
    const card = async () =>
      (await http().get(`/v1/stations/${id}`).set('Authorization', `Bearer ${client}`).expect(200)).body.barrierPhones;
    for (const phones of [[], ['+77001234567', '+77071234567']]) {
      expect(
        (
          await as(admin)
            .put(id, input({ ...base, barrierPhones: phones }))
            .expect(200)
        ).body.barrierPhones,
      ).toEqual(phones);
      expect(await card()).toEqual(phones);
    }
    await as(admin).put(id, input(base)).expect(200);
    expect(await card()).toBeNull();
    for (const bad of [['+996700000000'], ['87001234567'], Array(6).fill('+77001234567'), '+77001234567']) {
      await as(admin)
        .put(id, input({ ...base, barrierPhones: bad }))
        .expect(400);
    }
  });

  it('errors: 409 taken number, 400 partner/duplicate/validation, 404 unknown', async () => {
    expect(
      (
        await as(admin)
          .post(input({ ocppId: 'OTHER' }))
          .expect(409)
      ).body.code,
    ).toBe('station_exists');
    expect(
      (
        await as(admin)
          .post(input({ stationNo: 25, ocppId: 'X', partnerId: adminId, partnerRateBp: 7000 }))
          .expect(400)
      ).body.code,
    ).toBe('partner_not_found');
    for (const share of [{ partnerId }, { partnerId: null, partnerRateBp: 7000 }]) {
      expect(
        (
          await as(admin)
            .post(input({ stationNo: 30, ocppId: 'S', ...share }))
            .expect(400)
        ).body.code,
      ).toBe('partner_rate_mismatch');
    }
    await as(admin)
      .post(input({ stationNo: 31, ocppId: 'T', partnerId, partnerRateBp: 10_001 }))
      .expect(400);
    const dup = input({ stationNo: 26, ocppId: 'Y', connectors: [input().connectors[0], input().connectors[0]] });
    expect((await as(admin).post(dup).expect(400)).body.code).toBe('duplicate_connector');
    await as(admin)
      .post(input({ stationNo: 27, ocppId: 'bad id!' }))
      .expect(400);
    await as(admin)
      .post(input({ stationNo: 28, ocppId: 'Z', tariff: { pricePerKwh: 1.5 } }))
      .expect(400);
    await as(admin)
      .put(crypto.randomUUID(), input({ stationNo: 29, ocppId: 'W' }))
      .expect(404);
  });

  it('removing a connector with charging history → 409 connector_in_use, nothing changed', async () => {
    const { id } = await prisma.station.findUniqueOrThrow({ where: { number: 24 } });
    const c3 = await prisma.connector.findFirstOrThrow({ where: { stationId: id, ocppConnectorId: 3 } });
    await prisma.chargingSession.create({
      data: { stationId: id, connectorId: c3.id, idempotencyKey: 'k', idTag: 'T', limitEnergyWh: 5000 },
    });
    const body = input({ connectors: [input().connectors[0]] });
    expect((await as(admin).put(id, body).expect(409)).body.code).toBe('connector_in_use');
    expect(await prisma.connector.count({ where: { stationId: id } })).toBe(2);
  });

  it('DB keeps one active session per connector', async () => {
    const { id } = await prisma.station.findUniqueOrThrow({ where: { number: 24 } });
    const c1 = await prisma.connector.findFirstOrThrow({ where: { stationId: id, ocppConnectorId: 1 } });
    const s = { stationId: id, connectorId: c1.id, activeConnectorId: c1.id, idTag: 'T' };
    await prisma.chargingSession.create({ data: { ...s, idempotencyKey: 'a' } });
    await expect(prisma.chargingSession.create({ data: { ...s, idempotencyKey: 'b' } })).rejects.toThrow();
  });

  it('activeSessions: sessions in progress for the reboot dialog; finished ones are not listed', async () => {
    const { id } = await prisma.station.findUniqueOrThrow({ where: { number: 24 } });
    const c1 = await prisma.connector.findFirstOrThrow({ where: { stationId: id, ocppConnectorId: 1 } });
    await prisma.chargingSession.updateMany({ where: { idempotencyKey: 'k' }, data: { status: 'completed' } });
    const { activeSessions } = (await as(admin).get(`/${id}`).expect(200)).body as {
      activeSessions: { connectorId: string; startedAt: string }[];
    };
    expect(activeSessions).toEqual([{ id: expect.any(String), connectorId: c1.id, startedAt: expect.any(String) }]);
  });

  it('enabled: false → the client sees «Недоступна»: nothing free, connectors unavailable; audit has the change', async () => {
    const { id } = await prisma.station.findUniqueOrThrow({ where: { number: 24 } });
    await prisma.station.update({ where: { id }, data: { online: true } });
    const body = input({
      enabled: false,
      connectors: [input().connectors[0], { ...input().connectors[0], ocppConnectorId: 3 }],
    });
    expect((await as(admin).put(id, body).expect(200)).body.enabled).toBe(false);
    const card = (await http().get(`/v1/stations/${id}`).set('Authorization', `Bearer ${client}`).expect(200)).body;
    expect(card).toMatchObject({ online: true, enabled: false, availableConnectors: 0 });
    expect(card.connectors.map((c: { status: string }) => c.status)).toEqual(['unavailable', 'unavailable']);
    const last = await prisma.auditLog.findFirst({ where: { entityId: id }, orderBy: { createdAt: 'desc' } });
    expect(last).toMatchObject({ before: { enabled: true }, after: { enabled: false } });
    await expect(
      as(admin)
        .put(id, { ...body, enabled: undefined })
        .expect(400),
    ).resolves.toBeTruthy();
  });

  it('sessions: newest first with who charged, a deleted account → null; 404 unknown; 403 client', async () => {
    const { id } = await prisma.station.findUniqueOrThrow({ where: { number: 24 } });
    const c1 = await prisma.connector.findFirstOrThrow({ where: { stationId: id, ocppConnectorId: 1 } });
    const driver = await prisma.user.create({ data: { phone: '+77004440009', role: 'client', name: 'Азамат К.' } });
    const session = (key: string, userId: string | null, startedAt: Date) =>
      prisma.chargingSession.create({
        data: {
          stationId: id,
          connectorId: c1.id,
          idTag: 'T',
          idempotencyKey: key,
          userId,
          startedAt,
          status: 'completed',
        },
      });
    await session('s-old', null, new Date('2026-12-01T10:00:00Z'));
    await session('s-new', driver.id, new Date('2026-12-02T10:00:00Z'));
    const { items } = (await as(admin).get(`/${id}/sessions`).expect(200)).body as {
      items: { startedAt: string; client: unknown; receiptUrl: unknown }[];
    };
    const mine = items.filter((s) => s.startedAt.startsWith('2026-12-0'));
    expect(mine.map((s) => s.client)).toEqual([{ id: driver.id, phone: '+77004440009', name: 'Азамат К.' }, null]);
    expect(mine.every((s) => s.receiptUrl === null)).toBe(true);
    await as(admin).get(`/${crypto.randomUUID()}/sessions`).expect(404);
    await as(admin).get(`/${id}/sessions?cursor=nope`).expect(400);
    await as(client).get(`/${id}/sessions`).expect(403);
  });

  it('client → 403, no token → 401', async () => {
    expect((await as(client).get('').expect(403)).body.code).toBe('role_mismatch');
    await http().get('/v1/admin/stations').expect(401);
  });
});
