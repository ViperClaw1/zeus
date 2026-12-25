import { Logger } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { account, grant, hold, topup } from '../src/ledger/postings';
import { SessionsService } from '../src/sessions/sessions.service';

describe('/sessions (e2e, spec charging-session)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let redis: Redis;
  let alice: string;
  let aliceId: string;
  let bob: string;
  let bobId: string;
  let partner: string;
  let c1: string;
  let c2: string;
  let stationId: string;
  const http = () => request(app.getHttpServer());
  const start = (token: string, connectorId: string, key: string = crypto.randomUUID(), extra: object = {}) =>
    http()
      .post('/v1/sessions')
      .set('Authorization', `Bearer ${token}`)
      .set('Idempotency-Key', key)
      .send({ connectorId, ...extra });
  const get = (token: string, id: string) => http().get(`/v1/sessions/${id}`).set('Authorization', `Bearer ${token}`);
  const stop = (token: string, id: string) =>
    http().post(`/v1/sessions/${id}/stop`).set('Authorization', `Bearer ${token}`);
  const commands = async () =>
    (await redis.xrange('ocpp.commands', '-', '+')).map(([, f]) => JSON.parse(f[1] ?? '{}') as Record<string, unknown>);
  const publish = (stream: string, field: string, body: object) => redis.xadd(stream, '*', field, JSON.stringify(body));
  const eventually = async (token: string, id: string, check: (s: Record<string, unknown>) => boolean) => {
    for (let i = 0; i < 50; i++) {
      const body = (await get(token, id).expect(200)).body as Record<string, unknown>;
      if (check(body)) return body;
      await new Promise((r) => setTimeout(r, 100));
    }
    throw new Error(`session ${id} did not reach the state`);
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    redis = moduleRef.get(REDIS);
    await redis.flushdb();
    await app.init();
    await redis.set('csms:alive', 'e2e');
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    aliceId = (await prisma.user.create({ data: { phone: '+77005550001', role: 'client' } })).id;
    bobId = (await prisma.user.create({ data: { phone: '+77005550002', role: 'client' } })).id;
    const jwt = app.get(JwtService);
    alice = await jwt.signAsync({ sub: aliceId, role: 'client' });
    // 10 000 ₸ for Alice; Bob has nothing.
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
    await app
      .get(LedgerService)
      .post({ idempotencyKey: 'e2e:alice', kind: 'topup', entries: topup(aliceId, 1_000_000n, 'kaspi') });
    bob = await jwt.signAsync({ sub: bobId, role: 'client' });
    partner = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'partner' });
    const station = await prisma.station.create({
      data: {
        number: 97,
        name: 'S',
        lat: 43.2,
        lon: 76.9,
        ocppId: 'SESS-E2E',
        online: true,
        pricePerKwh: 10_000n,
        connectors: {
          create: [
            { ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60, status: 'available' },
            { ocppConnectorId: 2, type: 'TYPE2', currentType: 'AC', powerKw: 22, status: 'faulted' },
          ],
        },
      },
      include: { connectors: { orderBy: { ocppConnectorId: 'asc' } } },
    });
    stationId = station.id;
    [c1, c2] = station.connectors.map((c) => c.id) as [string, string];
  });

  afterAll(() => app.close());

  it('validation: no or bad key, bad connector → 400; partner → 403; unknown connector → 404', async () => {
    await http().post('/v1/sessions').set('Authorization', `Bearer ${alice}`).send({ connectorId: c1 }).expect(400);
    await start(alice, c1, 'not-a-uuid').expect(400);
    await start(alice, 'c1').expect(400);
    expect((await start(partner, c1).expect(403)).body.code).toBe('role_mismatch');
    await start(alice, crypto.randomUUID()).expect(404);
    expect(await commands()).toEqual([]);
  });

  it('faulted connector → 409 connector_unavailable; offline station → 409 station_offline', async () => {
    expect((await start(alice, c2).expect(409)).body.code).toBe('connector_unavailable');
    await redis.del('csms:alive');
    expect((await start(alice, c1).expect(409)).body.code).toBe('station_offline');
    await redis.set('csms:alive', 'e2e');
  });

  it('station disabled in the admin panel → 409 station_disabled, no command', async () => {
    const where = { connectors: { some: { id: c1 } } };
    await prisma.station.updateMany({ where, data: { enabled: false } });
    expect((await start(alice, c1).expect(409)).body.code).toBe('station_disabled');
    await prisma.station.updateMany({ where, data: { enabled: true } });
    expect(await commands()).toEqual([]);
  });

  const balance = async (acc: string) => app.get(LedgerService).balance(acc);
  const give = (userId: string, tiyn: bigint) =>
    app
      .get(LedgerService)
      .post({ idempotencyKey: `e2e:${crypto.randomUUID()}`, kind: 'adjustment', entries: grant(userId, tiyn) });
  /** Settlement runs right after the status change, so poll a little. */
  const balanceBecomes = async (acc: string, expected: bigint) => {
    for (let i = 0; i < 50 && (await balance(acc)) !== expected; i++) await new Promise((r) => setTimeout(r, 100));
    expect(await balance(acc)).toBe(expected);
  };

  it('402 insufficient_funds: empty wallet, or exactly 100 ₸; no command', async () => {
    expect((await start(bob, c1).expect(402)).body.code).toBe('insufficient_funds');
    await give(bobId, 10_000n);
    expect((await start(bob, c1).expect(402)).body.code).toBe('insufficient_funds');
    expect(await commands()).toEqual([]);
  });

  let first: string;

  it('start → 201 authorized, one RemoteStart; same key → same session; other key → 409', async () => {
    const key = crypto.randomUUID();
    // The limit is gone from the contract (2026-12-25): sending it is a validation error.
    expect((await start(alice, c1, key, { limit: { amount: 2_000_000 } }).expect(400)).body.code).toBe(
      'validation_failed',
    );
    const created = (await start(alice, c1, key).expect(201)).body;
    expect(created).toMatchObject({ status: 'authorized', stationId, connectorId: c1, energyWh: 0, cost: 0 });
    expect(created).not.toHaveProperty('holdAmount');
    expect(await balance(account.wallet(aliceId))).toBe(1_000_000n);
    first = created.id;
    expect((await start(alice, c1, key).expect(201)).body.id).toBe(first);
    expect((await start(alice, c1).expect(409)).body.code).toBe('session_active');
    await give(bobId, 10_000n);
    expect((await start(bob, c1).expect(409)).body.code).toBe('connector_busy');
    const [cmd, ...rest] = await commands();
    expect(rest).toEqual([]);
    expect(cmd).toMatchObject({
      type: 'RemoteStartTransaction',
      correlationId: first,
      stationId: 'SESS-E2E',
      connectorId: 1,
    });
    expect(cmd?.idTag).toMatch(/^[0-9A-F]{20}$/);
  });

  it("someone else's session → 404 on get and stop", async () => {
    await get(bob, first).expect(404);
    await stop(bob, first).expect(404);
  });

  it('station rejects RemoteStart → failed station_rejected, connector free again', async () => {
    await publish('ocpp.command-results', 'result', {
      correlationId: first,
      stationId: 'SESS-E2E',
      type: 'RemoteStartTransaction',
      status: 'Rejected',
      occurredAt: new Date().toISOString(),
    });
    await eventually(alice, first, (s) => s.status === 'failed' && s.failureReason === 'station_rejected');
    await balanceBecomes(account.wallet(aliceId), 1_000_000n); // nothing was taken
    await start(alice, c1).expect(201); // freed
  });

  it('full cycle: started → charging; stop → 202 stopping + RemoteStop; stopped → completed; stop → 409', async () => {
    const session = await prisma.chargingSession.findFirstOrThrow({ where: { status: 'authorized' } });
    await publish('ocpp.events', 'event', {
      eventId: 'x1',
      type: 'TransactionStarted',
      stationId: 'SESS-E2E',
      occurredAt: new Date().toISOString(),
      connectorId: 1,
      transactionId: 501,
      idTag: session.idTag,
      meterStartWh: 2_000,
    });
    await eventually(alice, session.id, (s) => s.status === 'charging');

    await stop(alice, session.id).expect(202);
    await stop(alice, session.id).expect(202); // stopping: nothing new
    expect((await get(alice, session.id)).body.status).toBe('stopping');
    const stops = (await commands()).filter((c) => c.type === 'RemoteStopTransaction');
    expect(stops).toEqual([expect.objectContaining({ correlationId: session.id, transactionId: 501 })]);

    await publish('ocpp.events', 'event', {
      eventId: 'x2',
      type: 'TransactionStopped',
      stationId: 'SESS-E2E',
      occurredAt: new Date().toISOString(),
      transactionId: 501,
      meterStopWh: 9_500,
      reason: 'Remote',
    });
    await eventually(alice, session.id, (s) => s.status === 'completed' && s.energyWh === 7_500 && s.cost === 75_000);
    expect((await stop(alice, session.id).expect(409)).body.code).toBe('session_finished');
    // 7.5 kWh × 100 ₸ taken from the wallet.
    await balanceBecomes(account.wallet(aliceId), 925_000n);
    await balanceBecomes(account.revenue, 75_000n);
  });

  it('one wallet, one charging: parallel starts on two connectors → one 201, one 409 session_active', async () => {
    await prisma.connector.update({ where: { id: c2 }, data: { status: 'available' } });
    const res = await Promise.all([start(alice, c1), start(alice, c2)]);
    expect(res.map((r) => r.status).sort()).toEqual([201, 409]);
    expect(res.find((r) => r.status === 409)!.body.code).toBe('session_active');
    await stop(alice, res.find((r) => r.status === 201)!.body.id).expect(202);
    await prisma.connector.update({ where: { id: c2 }, data: { status: 'faulted' } });
  });

  /** Bob's charging: started, then one sample per call. */
  const charging = async (transactionId: number) => {
    const { id } = (await start(bob, c1).expect(201)).body as { id: string };
    const { idTag } = await prisma.chargingSession.findUniqueOrThrow({ where: { id } });
    const t0 = Date.now(); // samples exactly 1 s apart
    let n = 0;
    const send = (body: object) =>
      publish('ocpp.events', 'event', {
        eventId: crypto.randomUUID(),
        stationId: 'SESS-E2E',
        occurredAt: new Date(t0 + 1000 * n++).toISOString(),
        connectorId: 1,
        transactionId,
        ...body,
      });
    await send({ type: 'TransactionStarted', idTag, meterStartWh: 0 });
    await eventually(bob, id, (s) => s.status === 'charging');
    const sample = (energyWh: number, socPercent?: number) =>
      send({ type: 'MeterValuesReceived', energyWh, socPercent });
    const stopped = (meterStopWh: number) => send({ type: 'TransactionStopped', meterStopWh, reason: 'Remote' });
    const remoteStops = async () =>
      (await commands()).filter((c) => c.type === 'RemoteStopTransaction' && c.correlationId === id).length;
    return { id, sample, stopped, remoteStops };
  };

  it('100 ₸ left → stopping low_balance + RemoteStop; a top-up while charging counts', async () => {
    await give(bobId, 20_000n); // 400 ₸, 1 kWh = 100 ₸
    const s = await charging(502);
    await give(bobId, 10_000n); // 500 ₸
    // 200 ₸ spent by 100 ₸ a sample: without the top-up the next one would leave less than 100 ₸.
    await s.sample(1_000);
    await s.sample(2_000);
    await eventually(bob, s.id, (b) => b.cost === 20_000 && b.status === 'charging');
    expect(await s.remoteStops()).toBe(0);
    await s.sample(3_000);
    await eventually(bob, s.id, (b) => b.status === 'stopping' && b.stopReason === 'low_balance');
    expect(await s.remoteStops()).toBe(1);
    await s.stopped(3_000);
    await eventually(bob, s.id, (b) => b.status === 'completed');
    await balanceBecomes(account.wallet(bobId), 20_000n);
  });

  it('cost above the balance → the wallet goes to 0, never below; the session costs what was paid', async () => {
    const s = await charging(503);
    await s.stopped(5_000); // 500 ₸ of 200 ₸: samples lost in an outage
    await balanceBecomes(account.wallet(bobId), 0n);
    await eventually(bob, s.id, (b) => b.status === 'completed' && b.energyWh === 5_000 && b.cost === 20_000);
  });

  it('battery at 100% → stopping battery_full + RemoteStop', async () => {
    await give(bobId, 100_000n);
    const s = await charging(504);
    await s.sample(1_000, 100);
    await eventually(bob, s.id, (b) => b.status === 'stopping' && b.stopReason === 'battery_full');
    expect(await s.remoteStops()).toBe(1);
    await s.stopped(1_000);
    await balanceBecomes(account.wallet(bobId), 90_000n);
  });

  it('a session started with a hold (before 2026-12-19) is settled from the hold', async () => {
    const post = app.get(LedgerService);
    const old = await prisma.chargingSession.create({
      data: {
        userId: bobId,
        stationId,
        connectorId: c1,
        status: 'completed',
        idempotencyKey: 'held',
        idTag: 'HELD',
        limitAmount: 50_000n,
        holdAmount: 50_000n,
        cost: 30_000n,
        settledAt: new Date(), // not for the sweep yet
      },
    });
    await post.post({ idempotencyKey: `session:${old.id}:hold`, kind: 'hold', entries: hold(bobId, 50_000n) });
    await prisma.chargingSession.update({ where: { id: old.id }, data: { settledAt: null } });
    await app.get(SessionsService).settlePending();
    await balanceBecomes(account.hold(bobId), 0n);
    await balanceBecomes(account.wallet(bobId), 60_000n);
    await prisma.chargingSession.deleteMany({ where: { userId: bobId } }); // the history test expects none
  });

  it('stop before the station started → failed cancelled', async () => {
    const { id } = (await start(alice, c1).expect(201)).body;
    await stop(alice, id).expect(202);
    expect((await get(alice, id)).body).toMatchObject({ status: 'failed', failureReason: 'cancelled' });
  });

  it('no TransactionStarted within 60 s → failed start_timeout', async () => {
    const { id } = (await start(alice, c1).expect(201)).body;
    await prisma.chargingSession.update({ where: { id }, data: { startedAt: new Date(Date.now() - 61_000) } });
    await app.get(SessionsService).expire();
    expect((await get(alice, id)).body).toMatchObject({ status: 'failed', failureReason: 'start_timeout' });
    await app.get(SessionsService).settlePending(); // bulk transitions settle in the sweep
    await balanceBecomes(account.wallet(aliceId), 925_000n);
  });

  it('history: own sessions only, newest first, 20 per page with a cursor', async () => {
    await prisma.chargingSession.createMany({
      data: Array.from({ length: 18 }, (_, i) => ({
        userId: aliceId,
        stationId,
        connectorId: c1,
        status: 'completed' as const,
        idempotencyKey: `old-${i}`,
        idTag: `OLD${i}`,
        limitEnergyWh: 5000,
        startedAt: new Date(Date.UTC(2026, 0, 1, 0, i)),
      })),
    });
    const page1 = (await http().get('/v1/sessions').set('Authorization', `Bearer ${alice}`).expect(200)).body;
    expect(page1.items).toHaveLength(20);
    expect(page1.items[0].startedAt > page1.items[19].startedAt).toBe(true);
    const page2 = (
      await http().get(`/v1/sessions?cursor=${page1.nextCursor}`).set('Authorization', `Bearer ${alice}`).expect(200)
    ).body;
    expect(page2).toMatchObject({ nextCursor: null });
    expect(page1.items.length + page2.items.length).toBe(23); // 5 from the tests above + 18
    expect((await http().get('/v1/sessions').set('Authorization', `Bearer ${bob}`).expect(200)).body).toEqual({
      items: [],
      nextCursor: null,
    });
  });

  it('station offline > 10 min while charging → failed station_offline, settled; a late StopTransaction adds the energy, not the cost', async () => {
    const before = await balance(account.wallet(aliceId));
    const session = await prisma.chargingSession.create({
      data: {
        userId: aliceId,
        pricePerKwh: 10_000n,
        cost: 40_000n,
        stationId,
        connectorId: c1,
        activeConnectorId: c1,
        status: 'charging',
        idempotencyKey: 'offline',
        idTag: 'OFFLINE1',
        limitEnergyWh: 50_000,
        ocppTransactionId: 777,
        meterStartWh: 1_000,
        energyWh: 4_000,
      },
    });
    const offlineFor = (min: number) =>
      prisma.station.update({
        where: { id: stationId },
        data: { online: false, offlineSince: new Date(Date.now() - min * 60_000) },
      });
    const status = async () => (await prisma.chargingSession.findUniqueOrThrow({ where: { id: session.id } })).status;
    const expire = () => app.get(SessionsService).expire();

    await offlineFor(9);
    await expire();
    expect(await status()).toBe('charging');

    await offlineFor(11);
    await redis.del('csms:alive'); // adapter down: station flags are stale, the rule waits
    await expire();
    expect(await status()).toBe('charging');

    await redis.set('csms:alive', 'e2e');
    await expire();
    expect(await prisma.chargingSession.findUniqueOrThrow({ where: { id: session.id } })).toMatchObject({
      status: 'failed',
      failureReason: 'station_offline',
      energyWh: 4_000, // closed on the last MeterValues
      activeConnectorId: null,
    });
    await app.get(SessionsService).settlePending();
    await balanceBecomes(account.wallet(aliceId), before - 40_000n);
    const warn = jest.spyOn(Logger.prototype, 'warn');

    // Back online and still charging: the closed session stays as it is, the station is told to stop.
    await publish('ocpp.events', 'event', {
      eventId: 'x2b',
      type: 'MeterValuesReceived',
      stationId: 'SESS-E2E',
      occurredAt: new Date().toISOString(),
      connectorId: 1,
      transactionId: 777,
      energyWh: 5_500,
    });
    const stops = async () =>
      (await commands()).filter((c) => c.type === 'RemoteStopTransaction' && c.correlationId === session.id);
    for (let i = 0; i < 50 && !(await stops()).length; i++) await new Promise((r) => setTimeout(r, 100));
    expect(await stops()).toEqual([expect.objectContaining({ stationId: 'SESS-E2E', transactionId: 777 })]);
    expect((await prisma.chargingSession.findUniqueOrThrow({ where: { id: session.id } })).energyWh).toBe(4_000);

    await publish('ocpp.events', 'event', {
      eventId: 'x3',
      type: 'TransactionStopped',
      stationId: 'SESS-E2E',
      occurredAt: new Date().toISOString(),
      transactionId: 777,
      meterStopWh: 6_500,
      reason: 'PowerLoss',
    });
    for (let i = 0; i < 50; i++) {
      const s = await prisma.chargingSession.findUniqueOrThrow({ where: { id: session.id } });
      if (s.energyWh === 5_500) {
        expect(s).toMatchObject({ status: 'failed', cost: 40_000n });
        await new Promise((r) => setTimeout(r, 100)); // the log line follows the UPDATE
        expect(warn).toHaveBeenCalledWith(expect.stringContaining(`${session.id}: 15000 tiyn`)); // 1.5 kWh
        warn.mockRestore();
        return expect(await balance(account.wallet(aliceId))).toBe(before - 40_000n);
      }
      await new Promise((r) => setTimeout(r, 100));
    }
    throw new Error('late StopTransaction not applied');
  });

  it('connector Available after the start, > 60 s, no StopTransaction → failed station_reset', async () => {
    await prisma.station.update({ where: { id: stationId }, data: { online: true, offlineSince: null } });
    const session = await prisma.chargingSession.create({
      data: {
        stationId,
        connectorId: c1,
        activeConnectorId: c1,
        status: 'charging',
        idempotencyKey: 'reset',
        idTag: 'RESET1',
        limitAmount: 100_000n,
        holdAmount: 0n,
        ocppTransactionId: 778,
        meterStartWh: 1_000,
        energyWh: 2_000,
      },
    });
    const row = () => prisma.chargingSession.findUniqueOrThrow({ where: { id: session.id } });
    const connector = () => prisma.connector.findUniqueOrThrow({ where: { id: c1 } });
    const expire = () => app.get(SessionsService).expire();
    const status = async (ocpp: string, expected: string) => {
      await publish('ocpp.events', 'event', {
        eventId: crypto.randomUUID(),
        type: 'ConnectorStatusChanged',
        stationId: 'SESS-E2E',
        connectorId: 1,
        status: ocpp,
        occurredAt: new Date().toISOString(),
      });
      for (let i = 0; i < 50; i++) {
        if ((await connector()).status === expected) return;
        await new Promise((r) => setTimeout(r, 100));
      }
      throw new Error(`connector did not become ${expected}`);
    };

    // Available from before the start does not count.
    await expire();
    expect((await row()).status).toBe('charging');

    // Available after the start: a normal stop's TransactionStopped may still be on its way.
    await status('Charging', 'charging');
    await status('Available', 'available');
    await expire();
    expect((await row()).status).toBe('charging');

    // A repeated Available keeps the age of the first one.
    const since = new Date(Date.now() - 2 * 60_000);
    await prisma.chargingSession.update({
      where: { id: session.id },
      data: { startedAt: new Date(Date.now() - 10 * 60_000) },
    });
    await prisma.connector.update({ where: { id: c1 }, data: { statusAt: since } });
    await status('Available', 'available');
    await new Promise((r) => setTimeout(r, 300));
    expect((await connector()).statusAt).toEqual(since);

    await expire();
    expect(await row()).toMatchObject({
      status: 'failed',
      failureReason: 'station_reset',
      energyWh: 2_000, // closed on the last MeterValues
      activeConnectorId: null,
    });
    await start(alice, c1).expect(201); // the connector is free again
  });
});
