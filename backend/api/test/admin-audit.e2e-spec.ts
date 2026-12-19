import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import type { AuditPage } from '../src/admin/admin-audit.service';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';

/** Spec admin-panel «Журнал аудита». */
describe('admin audit log (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let admin: string;
  let accountant: string;
  let adminId: string;
  let accountantId: string;
  let stationId: string;
  let connectorId: string;
  const gone = crypto.randomUUID();

  const get = (query = '', token = admin) =>
    request(app.getHttpServer()).get(`/v1/admin/audit${query}`).set('Authorization', `Bearer ${token}`);
  const page = async (query = '') => (await get(query).expect(200)).body as AuditPage;
  const actions = async (query: string) => (await page(query)).items.map((r) => r.action);

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    adminId = (await prisma.user.create({ data: { phone: '+77005580001', role: 'admin', name: 'Айдар' } })).id;
    accountantId = (await prisma.user.create({ data: { phone: '+77005580002', role: 'accountant' } })).id;
    const station = await prisma.station.create({
      data: {
        number: 24,
        ocppId: 'AUD-24',
        name: 'Тест',
        lat: 43.2,
        lon: 76.9,
        pricePerKwh: 12_000n,
        connectors: { create: { ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 } },
      },
      include: { connectors: true },
    });
    stationId = station.id;
    connectorId = station.connectors[0]!.id;
    const jwt = app.get(JwtService);
    admin = await jwt.signAsync({ sub: adminId, role: 'admin' });
    accountant = await jwt.signAsync({ sub: accountantId, role: 'accountant' });

    // Almaty is UTC+5: 2026-12-01 19:00Z is already December 2 there.
    await prisma.auditLog.createMany({
      data: [
        { actorId: gone, action: 'station.create', entityId: stationId, createdAt: '2026-12-01T18:59:59Z' },
        { actorId: adminId, action: 'user.create', entityId: accountantId, createdAt: '2026-12-01T19:00:00Z' },
        {
          actorId: accountantId,
          action: 'opex.add',
          entityId: stationId,
          after: { item: 'Аренда', amount: 5_000_000 },
          createdAt: '2026-12-02T18:59:59Z',
        },
        { actorId: adminId, action: 'connector.unlock', entityId: connectorId, createdAt: '2026-12-02T19:00:00Z' },
        { actorId: adminId, action: 'user.delete', entityId: gone, createdAt: '2026-12-03T10:00:00Z' },
      ],
    });
  });

  afterAll(() => app.close());

  it('newest first, with the names of the actor and the entity; deleted ones leave only the id', async () => {
    const { items, nextCursor } = await page();
    expect(nextCursor).toBeNull();
    expect(items.map((r) => [r.action, r.actor?.name ?? r.actor?.phone, r.entityName])).toEqual([
      ['user.delete', 'Айдар', null],
      ['connector.unlock', 'Айдар', 'ZEUS #24'],
      ['opex.add', '+77005580002', 'ZEUS #24'],
      ['user.create', 'Айдар', '+77005580002'],
      ['station.create', undefined, 'ZEUS #24'],
    ]);
    expect(items[2]).toMatchObject({ before: null, after: { item: 'Аренда', amount: 5_000_000 } });
    expect(items[4]).toMatchObject({ actorId: gone, actor: null });
  });

  it('filters by action or group, actor, entity (a station with its connectors) and Almaty days', async () => {
    expect(await actions('?action=user')).toEqual(['user.delete', 'user.create']);
    expect(await actions('?action=user.create')).toEqual(['user.create']);
    expect(await actions('?action=use')).toEqual([]);
    expect(await actions(`?actorId=${accountantId}`)).toEqual(['opex.add']);
    expect(await actions(`?entityId=${stationId}`)).toEqual(['connector.unlock', 'opex.add', 'station.create']);
    expect(await actions('?from=2026-12-02&to=2026-12-02')).toEqual(['opex.add', 'user.create']);
    expect(await actions(`?to=2026-12-02&entityId=${stationId}`)).toEqual(['opex.add', 'station.create']);
  });

  it('pages of 50 with a cursor, nothing lost or repeated among equal timestamps', async () => {
    const createdAt = new Date('2026-11-01T00:00:00Z');
    await prisma.auditLog.createMany({
      data: Array.from({ length: 70 }, () => ({ actorId: adminId, action: 'page.test', entityId: gone, createdAt })),
    });
    const first = await page('?action=page.test');
    const second = await page(`?action=page.test&cursor=${first.nextCursor}`);
    expect([first.items.length, second.items.length, second.nextCursor]).toEqual([50, 20, null]);
    expect(new Set([...first.items, ...second.items].map((r) => r.id)).size).toBe(70);
  });

  it('validation → 400; the accountant → 403', async () => {
    for (const bad of ['action=User%25', 'actorId=1', 'entityId=x', 'from=2026-02-30', 'to=02.12.2026', 'cursor=1']) {
      expect((await get(`?${bad}`).expect(400)).body.code).toBe('validation_failed');
    }
    await get('', accountant).expect(403);
  });
});
