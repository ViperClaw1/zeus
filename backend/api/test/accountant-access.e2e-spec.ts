import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';

type Method = 'get' | 'post' | 'put' | 'delete';

/** Spec admin-panel «Доступ бухгалтера»: everything else under /admin is 403 for the accountant. */
const OPEN = [
  'get /admin/partners/:partnerId/documents',
  'get /admin/partners/:partnerId/payouts',
  'get /admin/partners/:partnerId/profile',
  'get /admin/reports.xlsx',
  'get /admin/stations',
  'get /admin/stations/:stationId',
  'get /admin/stations/:stationId/months/:month',
  'get /admin/stations/:stationId/stats',
  'get /admin/stats',
  'post /admin/partners/:partnerId/payouts',
  'post /admin/stations/:stationId/months/:month/close',
  'post /admin/stations/:stationId/months/:month/opex',
  'delete /admin/stations/:stationId/months/:month/opex/:opexId',
];

describe('accountant access (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let accountantId: string;
  let accountant: string;

  const http = (method: Method, path: string) =>
    request(app.getHttpServer())[method](`/v1${path}`).set('Authorization', `Bearer ${accountant}`);

  /** Every registered /admin route, from the Express router itself. */
  function adminRoutes(): string[] {
    const { router } = app.getHttpAdapter().getInstance() as unknown as {
      router: { stack: { route?: { path: string; methods: Record<string, boolean> } }[] };
    };
    return router.stack.flatMap(({ route }) =>
      route?.path.startsWith('/v1/admin/')
        ? Object.keys(route.methods).map((m) => `${m} ${route.path.slice('/v1'.length)}`)
        : [],
    );
  }

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    accountantId = (await prisma.user.create({ data: { phone: '+77005570001', role: 'accountant' } })).id;
    accountant = await app.get(JwtService).signAsync({ sub: accountantId, role: 'accountant' });
  });

  afterAll(() => app.close());

  it('opens exactly the finance routes, 403 role_mismatch on every other /admin route', async () => {
    const routes = adminRoutes();
    expect(routes.length).toBeGreaterThan(OPEN.length);
    const opened: string[] = [];
    for (const route of routes) {
      const [method, path] = route.split(' ') as [Method, string];
      const res = await http(
        method,
        path.replace(':month', '2026-11').replace(/:\w+/g, () => crypto.randomUUID()),
      );
      if (res.status !== 403) opened.push(route);
      else expect(res.body.code).toBe('role_mismatch');
    }
    expect(opened.sort()).toEqual([...OPEN].sort());
  });

  it('keeps opex under own name in the audit log', async () => {
    const station = await prisma.station.create({
      data: {
        number: 901,
        ocppId: 'ACC-901',
        name: 'Тест',
        address: 'ул. Тестовая, 1',
        lat: 43.2,
        lon: 76.9,
        pricePerKwh: 12_000n,
      },
    });
    const month = `/admin/stations/${station.id}/months/2026-11`;
    expect((await http('get', '/admin/stations').expect(200)).body).toHaveLength(1);
    await http('post', `${month}/opex`).send({ item: 'Аренда', amount: 5_000_000 }).expect(201);
    expect((await http('get', month).expect(200)).body.opex).toMatchObject([{ amount: 5_000_000 }]);
    expect(await prisma.auditLog.count({ where: { actorId: accountantId } })).toBe(1);
  });
});
