import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type { ChargingSession } from '@prisma/client';
import type Redis from 'ioredis';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

describe('ocpp.events → charging session (e2e, spec charging-session)', () => {
  let app: NestExpressApplication;
  let redis: Redis;
  let prisma: PrismaService;
  let sessionId: string;
  let connectorId: string;
  let n = 0;
  const at = (sec: number) => new Date(Date.UTC(2026, 11, 10, 12, 0, sec)).toISOString();
  const publish = (e: object) =>
    redis.xadd('ocpp.events', '*', 'event', JSON.stringify({ eventId: `t${n++}`, stationId: 'TX-E2E', ...e }));
  const eventually = async (check: (s: ChargingSession) => boolean) => {
    for (let i = 0; i < 50; i++) {
      const s = await prisma.chargingSession.findUniqueOrThrow({ where: { id: sessionId } });
      if (check(s)) return s;
      await new Promise((r) => setTimeout(r, 100));
    }
    throw new Error('session state not reached');
  };
  /** Events are handled in stream order: once this marker is applied, everything before it is too. */
  const settled = async () => {
    await publish({ type: 'StationConnected', occurredAt: at(0) });
    for (let i = 0; i < 50 && (await redis.xpending('ocpp.events', 'api'))[0] !== 0; i++) {
      await new Promise((r) => setTimeout(r, 100));
    }
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    redis = moduleRef.get(REDIS);
    await redis.flushdb();
    await app.init();
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    const station = await prisma.station.create({
      data: {
        number: 98,
        name: 'TX',
        lat: 43.2,
        lon: 76.9,
        ocppId: 'TX-E2E',
        pricePerKwh: 10_000n,
        connectors: { create: [{ ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 }] },
      },
      include: { connectors: true },
    });
    connectorId = station.connectors[0]!.id;
    sessionId = (
      await prisma.chargingSession.create({
        data: {
          stationId: station.id,
          connectorId,
          activeConnectorId: connectorId,
          status: 'authorized',
          idempotencyKey: 'k',
          idTag: 'SESS-TAG',
          limitAmount: 500_000n,
        },
      })
    ).id;
  });

  afterAll(() => app.close());

  it('TransactionStarted with another tag or connector → no match', async () => {
    const start = { type: 'TransactionStarted', occurredAt: at(1), transactionId: 41, meterStartWh: 0 };
    await publish({ ...start, connectorId: 1, idTag: 'OTHER' });
    await publish({ ...start, connectorId: 2, idTag: 'SESS-TAG' });
    await settled();
    expect(await prisma.chargingSession.findUniqueOrThrow({ where: { id: sessionId } })).toMatchObject({
      status: 'authorized',
      ocppTransactionId: null,
    });
  });

  it('started → charging with transactionId and meterStart', async () => {
    await publish({
      type: 'TransactionStarted',
      occurredAt: at(2),
      connectorId: 1,
      transactionId: 42,
      idTag: 'SESS-TAG',
      meterStartWh: 1_000_000,
    });
    await eventually((s) => s.status === 'charging' && s.ocppTransactionId === 42 && s.meterStartWh === 1_000_000);
  });

  it('meter values: energy relative to meterStart; an older sample is ignored', async () => {
    const meter = { type: 'MeterValuesReceived', connectorId: 1, transactionId: 42 };
    await publish({ ...meter, occurredAt: at(20), energyWh: 1_002_500, powerW: 60_000, socPercent: 35 });
    await eventually((s) => s.energyWh === 2_500 && s.powerW === 60_000 && s.socPercent === 35);
    await publish({ ...meter, occurredAt: at(10), energyWh: 1_001_000, powerW: 1 }); // delivered late
    await publish({ ...meter, occurredAt: at(30), powerW: 58_000 }); // power only: energy kept
    const s = await eventually((x) => x.powerW === 58_000);
    expect(s).toMatchObject({ energyWh: 2_500, socPercent: 35, lastMeterAt: new Date(at(30)) });
    expect(s.meterIntervalMs).toBe(10_000); // at(20) → at(30); the late at(10) sample was ignored
  });

  it('meter interval keeps the shortest gap between samples', async () => {
    await publish({
      type: 'MeterValuesReceived',
      connectorId: 1,
      transactionId: 42,
      occurredAt: at(37),
      powerW: 57_000,
    });
    await eventually((s) => s.powerW === 57_000 && s.meterIntervalMs === 7_000);
    await publish({
      type: 'MeterValuesReceived',
      connectorId: 1,
      transactionId: 42,
      occurredAt: at(39),
      powerW: 56_000,
    });
    await eventually((s) => s.powerW === 56_000 && s.meterIntervalMs === 2_000);
  });

  it('stopped → completed, final energy from meterStop, connector free; replays change nothing', async () => {
    const stop = { type: 'TransactionStopped', occurredAt: at(40), transactionId: 42, meterStopWh: 1_003_000 };
    await publish({ ...stop, reason: 'Remote' });
    await eventually((s) => s.status === 'completed');
    await publish({ ...stop, meterStopWh: 1_009_999 });
    await publish({
      type: 'TransactionStarted',
      occurredAt: at(2),
      connectorId: 1,
      transactionId: 42,
      idTag: 'SESS-TAG',
      meterStartWh: 0,
    });
    await settled();
    expect(await prisma.chargingSession.findUniqueOrThrow({ where: { id: sessionId } })).toMatchObject({
      status: 'completed',
      energyWh: 3_000,
      powerW: 0,
      endedAt: new Date(at(40)),
      activeConnectorId: null,
      meterStartWh: 1_000_000,
    });
  });
});
