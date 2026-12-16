import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';

/** Spec partner-mode «Профиль»: the admin enters details, the partner reads own with a masked account. */
describe('partner profile (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let admin: string;
  let partnerA: string;
  let partnerAId: string;
  let partnerB: string;
  let clientId: string;
  let client: string;

  const http = (token: string, method: 'get' | 'put', path: string) =>
    request(app.getHttpServer())[method](`/v1${path}`).set('Authorization', `Bearer ${token}`);
  const input = {
    name: 'ОсОО «Энерджи Плюс»',
    taxId: '02507202410018',
    contactName: 'Эрлан Маматов',
    email: 'partner@energyplus.kg',
    bankName: 'Оптима Банк',
    bankAccount: 'KG21OPTI0000000000004417',
    contractNumber: '18/07-24',
    contractFrom: '2024-07-18',
    contractTo: '2027-07-18',
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    const user = (phone: string, role: 'admin' | 'partner' | 'client') => prisma.user.create({ data: { phone, role } });
    const [adm, a, b, driver] = await Promise.all([
      user('+77005590001', 'admin'),
      user('+996312908070', 'partner'),
      user('+77005590003', 'partner'),
      user('+77005590004', 'client'),
    ]);
    const station = (number: number, rate: number) =>
      prisma.station.create({
        data: {
          number,
          name: `P${number}`,
          lat: 43.2,
          lon: 76.9,
          ocppId: `PRF-${number}`,
          pricePerKwh: 10_000n,
          partnerId: a.id,
          partnerRateBp: rate,
        },
      });
    await Promise.all([station(51, 3000), station(52, 3000), station(53, 5000)]);
    const jwt = app.get(JwtService);
    partnerAId = a.id;
    clientId = driver.id;
    admin = await jwt.signAsync({ sub: adm.id, role: 'admin' });
    partnerA = await jwt.signAsync({ sub: a.id, role: 'partner' });
    partnerB = await jwt.signAsync({ sub: b.id, role: 'partner' });
    client = await jwt.signAsync({ sub: driver.id, role: 'client' });
  });

  afterAll(() => app.close());

  it('before the admin fills it: phone and stations, the rest null', async () => {
    expect((await http(partnerA, 'get', '/partner/profile').expect(200)).body).toEqual({
      name: null,
      phone: '+996312908070',
      taxId: null,
      contactName: null,
      email: null,
      bankName: null,
      bankAccount: null,
      contractNumber: null,
      contractFrom: null,
      contractTo: null,
      stationsTotal: 3,
      ratesBp: [3000, 5000],
    });
  });

  it('admin sets it (audited, full account); partner sees the account masked', async () => {
    const saved = (await http(admin, 'put', `/admin/partners/${partnerAId}/profile`).send(input).expect(200)).body;
    expect(saved).toMatchObject({ ...input, stationsTotal: 3 });
    expect((await http(partnerA, 'get', '/partner/profile').expect(200)).body).toMatchObject({
      ...input,
      bankAccount: '•••• 4417',
    });
    const changed = { ...input, email: null, contractTo: null, bankAccount: 'KG21OPTI0000000000009999' };
    await http(admin, 'put', `/admin/partners/${partnerAId}/profile`).send(changed).expect(200);
    expect((await http(admin, 'get', `/admin/partners/${partnerAId}/profile`).expect(200)).body).toMatchObject(changed);
    expect(await prisma.auditLog.count({ where: { entityId: partnerAId, action: 'partner.profile' } })).toBe(2);
  });

  it('validation; unknown or non-partner id → 404', async () => {
    const path = `/admin/partners/${partnerAId}/profile`;
    for (const bad of [
      { ...input, taxId: '123' },
      { ...input, bankAccount: 'kg 21 opti' },
      { ...input, email: 'nope' },
      { ...input, contractFrom: '2024-02-30' },
      { ...input, contractTo: '2024-07-17' },
      { ...input, name: '' },
      { ...input, extra: 1 },
    ]) {
      await http(admin, 'put', path).send(bad).expect(400);
    }
    await http(admin, 'put', `/admin/partners/${clientId}/profile`).send(input).expect(404);
    await http(admin, 'get', `/admin/partners/${crypto.randomUUID()}/profile`).expect(404);
  });

  it('another partner sees only theirs; client and partner on admin route 403 (rule 3)', async () => {
    expect((await http(partnerB, 'get', '/partner/profile').expect(200)).body).toMatchObject({
      taxId: null,
      stationsTotal: 0,
      ratesBp: [],
    });
    await http(client, 'get', '/partner/profile').expect(403);
    await http(partnerA, 'get', `/admin/partners/${partnerAId}/profile`).expect(403);
  });
});
