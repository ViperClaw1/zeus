import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { capture, grant, hold } from '../src/ledger/postings';

/** Specs admin-panel and partner-mode: revenue and energy by hour, day and month. */
describe('stats (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let ledger: LedgerService;
  let admin: string;
  let partnerA: string;
  let partnerB: string;
  let client: string;
  let a1: string;
  let b1: string;
  let conn1: string;
  let conn2: string;

  const get = (token: string, path: string) =>
    request(app.getHttpServer()).get(`/v1${path}`).set('Authorization', `Bearer ${token}`);

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    ledger = app.get(LedgerService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
    const user = (phone: string, role: 'admin' | 'partner' | 'client') => prisma.user.create({ data: { phone, role } });
    const [boss, a, b, driver] = await Promise.all([
      user('+77005580001', 'admin'),
      user('+77005580002', 'partner'),
      user('+77005580003', 'partner'),
      user('+77005580004', 'client'),
    ]);
    const station = async (number: number, partnerId: string, connectors: number) =>
      prisma.station.create({
        data: {
          number,
          name: `S${number}`,
          address: `ул. ${number}`,
          lat: 43.2,
          lon: 76.9,
          ocppId: `STAT-${number}`,
          pricePerKwh: 10_000n,
          partnerId,
          partnerRateBp: 3000,
          connectors: {
            create: Array.from({ length: connectors }, (_, i) => ({
              ocppConnectorId: i + 1,
              type: 'CCS2' as const,
              currentType: 'DC' as const,
              powerKw: 60,
            })),
          },
        },
        include: { connectors: { orderBy: { ocppConnectorId: 'asc' } } },
      });
    const sa = await station(1, a.id, 2);
    const sb = await station(2, b.id, 1);
    [a1, b1, conn1, conn2] = [sa.id, sb.id, sa.connectors[0]!.id, sa.connectors[1]!.id];

    /** An ended session; `cost` > 0 → settled to revenue like a real capture. */
    const session = async (
      connectorId: string,
      status: 'completed' | 'failed' | 'charging',
      startedAt: string,
      endedAt: string | null,
      energyWh: number,
      cost: bigint,
    ) => {
      const c = await prisma.connector.findUniqueOrThrow({ where: { id: connectorId } });
      const s = await prisma.chargingSession.create({
        data: {
          stationId: c.stationId,
          connectorId,
          userId: driver.id,
          idempotencyKey: crypto.randomUUID(),
          idTag: 'T',
          status,
          limitAmount: cost || 1n,
          energyWh,
          startedAt: new Date(startedAt),
          endedAt: endedAt ? new Date(endedAt) : null,
        },
      });
      if (cost === 0n) return;
      await ledger.post({ idempotencyKey: `grant:${s.id}`, kind: 'adjustment', entries: grant(driver.id, cost) });
      await ledger.post({ idempotencyKey: `session:${s.id}:hold`, kind: 'hold', entries: hold(driver.id, cost) });
      await ledger.post({
        idempotencyKey: `session:${s.id}:settle`,
        kind: 'capture',
        entries: capture(driver.id, cost, cost),
      });
    };
    // 10 Nov 2026 in Almaty = [2026-11-09T19:00Z, 2026-11-10T19:00Z).
    await session(conn1, 'completed', '2026-11-10T09:00:00Z', '2026-11-10T09:30:00Z', 10_000, 1_000_000n); // 14:30
    await session(conn2, 'completed', '2026-11-10T09:20:00Z', '2026-11-10T09:50:00Z', 5_000, 500_000n); // 14:50
    await session(conn1, 'failed', '2026-11-10T03:00:00Z', '2026-11-10T03:10:00Z', 200, 0n); // 08:10
    await session(conn1, 'completed', '2026-11-09T09:00:00Z', '2026-11-09T10:00:00Z', 3_000, 300_000n); // the day before
    await session(conn1, 'completed', '2026-11-10T19:00:00Z', '2026-11-10T19:30:00Z', 7_000, 700_000n); // 11 Nov, 00:30
    await session(conn1, 'charging', '2026-11-10T10:00:00Z', null, 999, 0n); // not ended: not counted
    await session(
      sb.connectors[0]!.id,
      'completed',
      '2026-11-10T08:00:00Z',
      '2026-11-10T09:00:00Z',
      90_000,
      9_000_000n,
    );

    const jwt = app.get(JwtService);
    admin = await jwt.signAsync({ sub: boss.id, role: 'admin' });
    partnerA = await jwt.signAsync({ sub: a.id, role: 'partner' });
    partnerB = await jwt.signAsync({ sub: b.id, role: 'partner' });
    client = await jwt.signAsync({ sub: driver.id, role: 'client' });
  });

  afterAll(() => app.close());

  it('station day: hourly series, totals, the day before, connectors', async () => {
    const s = (await get(admin, `/admin/stations/${a1}/stats?period=day&date=2026-11-10`).expect(200)).body;
    expect(s.from).toBe('2026-11-09T19:00:00.000Z');
    expect(s.to).toBe('2026-11-10T19:00:00.000Z');
    expect(s.totals).toEqual({
      revenue: 1_500_000,
      energyWh: 15_200,
      sessions: 2,
      failedSessions: 1,
      chargeSeconds: 1800 + 1800 + 600,
    });
    expect(s.previous).toEqual({
      revenue: 300_000,
      energyWh: 3_000,
      sessions: 1,
      failedSessions: 0,
      chargeSeconds: 3600,
    });
    expect(s.series).toHaveLength(24);
    expect(s.series[14]).toEqual({
      from: '2026-11-10T09:00:00.000Z',
      revenue: 1_500_000,
      energyWh: 15_000,
      sessions: 2,
    });
    expect(s.series[8]).toMatchObject({ energyWh: 200, sessions: 0, revenue: 0 });
    expect(s.series[0]).toMatchObject({ energyWh: 0, sessions: 0 });
    expect(s.connectors).toEqual([
      { connectorId: conn1, ocppConnectorId: 1, sessions: 1, energyWh: 10_200 },
      { connectorId: conn2, ocppConnectorId: 2, sessions: 1, energyWh: 5_000 },
    ]);
  });

  it('station week: daily series, Monday 9 Nov to Sunday 15 Nov', async () => {
    const s = (await get(admin, `/admin/stations/${a1}/stats?period=week&date=2026-11-10`).expect(200)).body;
    expect(s.series.map((b: { revenue: number }) => b.revenue)).toEqual([300_000, 1_500_000, 700_000, 0, 0, 0, 0]);
    expect(s.totals.sessions).toBe(4);
  });

  it('network: all stations, the biggest revenue first', async () => {
    const n = (await get(admin, '/admin/stats?period=day&date=2026-11-10').expect(200)).body;
    expect(n.totals.revenue).toBe(10_500_000);
    expect(n.stations).toEqual([
      { stationId: b1, number: 2, name: 'S2', address: 'ул. 2', revenue: 9_000_000, energyWh: 90_000, sessions: 1 },
      { stationId: a1, number: 1, name: 'S1', address: 'ул. 1', revenue: 1_500_000, energyWh: 15_200, sessions: 2 },
    ]);
    const year = (await get(admin, '/admin/stats?period=year&date=2026-11-10').expect(200)).body;
    expect(year.series).toHaveLength(12);
    expect(year.series[10].revenue).toBe(11_500_000); // November
  });

  it('partner: own station only; a foreign or unknown one is 404 (rule 3)', async () => {
    const own = (await get(partnerA, `/partner/stations/${a1}/stats?period=day&date=2026-11-10`).expect(200)).body;
    expect(own.totals.revenue).toBe(1_500_000);
    await get(partnerA, `/partner/stations/${b1}/stats?period=day`).expect(404);
    await get(partnerB, `/partner/stations/${a1}/stats?period=day`).expect(404);
    await get(partnerA, `/partner/stations/${crypto.randomUUID()}/stats?period=day`).expect(404);
  });

  it('roles and validation', async () => {
    await get(client, `/admin/stations/${a1}/stats?period=day`).expect(403);
    await get(partnerA, '/admin/stats?period=day').expect(403);
    await get(client, `/partner/stations/${a1}/stats?period=day`).expect(403);
    await get(admin, `/admin/stations/${crypto.randomUUID()}/stats?period=day`).expect(404);
    await get(admin, '/admin/stats').expect(400);
    await get(admin, '/admin/stats?period=hour').expect(400);
    await get(admin, '/admin/stats?period=day&date=2026-02-30').expect(400);
  });
});
