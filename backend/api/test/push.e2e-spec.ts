import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { grant } from '../src/ledger/postings';
import { FakePushProvider, PushProvider } from '../src/push/providers/push.provider';

/** Spec notifications: device tokens and session pushes through the real BullMQ queue (fake FCM). */
describe('/me/devices and session pushes (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let redis: Redis;
  let fake: FakePushProvider;
  let alice: string;
  let aliceId: string;
  let bob: string;
  let bobId: string;
  let n = 0;
  const http = () => request(app.getHttpServer());
  const put = (token: string, body: object) =>
    http().put('/v1/me/devices').set('Authorization', `Bearer ${token}`).send(body);
  const del = (token: string, device: string) =>
    http()
      .delete(`/v1/me/devices/${encodeURIComponent(device)}`)
      .set('Authorization', `Bearer ${token}`);
  const owner = async (token: string) => (await prisma.device.findUnique({ where: { token } }))?.userId ?? null;
  const at = (sec: number) => new Date(Date.UTC(2026, 11, 11, 12, 0, sec)).toISOString();
  const publish = (e: object) =>
    redis.xadd('ocpp.events', '*', 'event', JSON.stringify({ eventId: `p${n++}`, stationId: 'PUSH-E2E', ...e }));
  const sent = async (count: number) => {
    for (let i = 0; i < 100 && fake.sent.length < count; i++) await new Promise((r) => setTimeout(r, 100));
    await new Promise((r) => setTimeout(r, 300)); // a duplicate would show up here
    return fake.sent.map((s) => `${s.msg.kind}@${s.token}`).sort();
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    redis = moduleRef.get(REDIS);
    await redis.flushdb();
    await app.init();
    prisma = app.get(PrismaService);
    fake = app.get(PushProvider) as FakePushProvider;
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    aliceId = (await prisma.user.create({ data: { phone: '+77005560001', role: 'client' } })).id;
    bobId = (await prisma.user.create({ data: { phone: '+77005560002', role: 'client' } })).id;
    const jwt = app.get(JwtService);
    alice = await jwt.signAsync({ sub: aliceId, role: 'client' });
    bob = await jwt.signAsync({ sub: bobId, role: 'client' });
  });

  afterAll(() => app.close());

  it('register: validated, idempotent; the same token on another account moves there', async () => {
    await http().put('/v1/me/devices').send({ token: 'T:1', platform: 'android' }).expect(401);
    await put(alice, { token: 'T:1', platform: 'windows' }).expect(400);
    await put(alice, { token: '', platform: 'ios' }).expect(400);
    await put(alice, { token: 'T:1', platform: 'android' }).expect(204);
    await put(alice, { token: 'T:1', platform: 'android' }).expect(204);
    expect(await prisma.device.count()).toBe(1);
    await put(bob, { token: 'T:1', platform: 'ios' }).expect(204);
    expect(await owner('T:1')).toBe(bobId);
  });

  it('unregister: own token only; a foreign or unknown one is 204 and stays', async () => {
    await del(alice, 'T:1').expect(204);
    expect(await owner('T:1')).toBe(bobId);
    await del(alice, 'nope').expect(204);
    await del(bob, 'T:1').expect(204);
    expect(await owner('T:1')).toBeNull();
  });

  it('a charging session pushes started and completed to every device, once each', async () => {
    await put(alice, { token: 'A:phone', platform: 'android' }).expect(204);
    await put(alice, { token: 'A:tablet', platform: 'ios' }).expect(204);
    await put(bob, { token: 'B:phone', platform: 'android' }).expect(204);
    const station = await prisma.station.create({
      data: {
        number: 96,
        name: 'P',
        lat: 43.2,
        lon: 76.9,
        ocppId: 'PUSH-E2E',
        pricePerKwh: 10_000n,
        connectors: { create: [{ ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 }] },
      },
      include: { connectors: true },
    });
    const connectorId = station.connectors[0]!.id;
    await prisma.chargingSession.create({
      data: {
        userId: aliceId,
        stationId: station.id,
        connectorId,
        activeConnectorId: connectorId,
        status: 'authorized',
        idempotencyKey: 'push',
        idTag: 'PUSH-TAG',
        limitAmount: 500_000n,
      },
    });
    // Money on the wallet: no stop on a low balance in between.
    await app
      .get(LedgerService)
      .post({ idempotencyKey: `push:${aliceId}`, kind: 'adjustment', entries: grant(aliceId, 500_000n) });
    const start = { type: 'TransactionStarted', connectorId: 1, transactionId: 77, idTag: 'PUSH-TAG', meterStartWh: 0 };
    await publish({ ...start, occurredAt: at(1) });
    await publish({
      type: 'MeterValuesReceived',
      connectorId: 1,
      transactionId: 77,
      occurredAt: at(11),
      energyWh: 500,
    });
    expect(await sent(2)).toEqual(['charging_started@A:phone', 'charging_started@A:tablet']);

    await publish({ type: 'TransactionStopped', occurredAt: at(20), transactionId: 77, meterStopWh: 900 });
    await publish({ type: 'TransactionStopped', occurredAt: at(20), transactionId: 77, meterStopWh: 900 }); // replay
    expect(await sent(4)).toEqual([
      'charging_completed@A:phone',
      'charging_completed@A:tablet',
      'charging_started@A:phone',
      'charging_started@A:tablet',
    ]);
    expect(fake.sent.every((s) => s.msg.sessionId && !s.token.startsWith('B:'))).toBe(true);
  });
});
