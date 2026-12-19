import { createHash } from 'node:crypto';
import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { capture, grant, hold } from '../src/ledger/postings';

/** Spec admin-panel «Пользователи»: list, card, create, block, delete; audit of every change. */
describe('admin users (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let admin: string;
  let adminId: string;
  let accountant: string;
  let partnerToken: string;
  const ids: Record<string, string> = {};

  const http = () => request(app.getHttpServer());
  const as = (token: string) => ({
    get: (path: string) => http().get(`/v1${path}`).set('Authorization', `Bearer ${token}`),
    post: (path: string, body: object) => http().post(`/v1${path}`).set('Authorization', `Bearer ${token}`).send(body),
    put: (path: string, body: object) => http().put(`/v1${path}`).set('Authorization', `Bearer ${token}`).send(body),
    delete: (path: string) => http().delete(`/v1${path}`).set('Authorization', `Bearer ${token}`),
  });

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    const ledger = app.get(LedgerService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
    // A minute apart: the list is newest first, and rows of the same millisecond have no order.
    const start = Date.now() - 3_600_000;
    const user = async (
      key: string,
      phone: string,
      role: 'admin' | 'accountant' | 'partner' | 'client',
      name?: string,
    ) => {
      ids[key] = (
        await prisma.user.create({
          data: { phone, role, name: name ?? null, createdAt: new Date(start + Object.keys(ids).length * 60_000) },
        })
      ).id;
    };
    await user('admin', '+77005590001', 'admin', 'Rin');
    await user('accountant', '+77005590002', 'accountant', 'Гульнара');
    await user('partner', '+77005590003', 'partner', 'ОсОО «Энерджи Плюс»');
    await user('partnerEmpty', '+77005590004', 'partner');
    await user('rich', '+77005590005', 'client', 'Азамат Касымов');
    await user('empty', '+77005590006', 'client');
    const station = await prisma.station.create({
      data: {
        number: 1,
        name: 'S1',
        lat: 43.2,
        lon: 76.9,
        ocppId: 'USR-1',
        pricePerKwh: 10_000n,
        partnerId: ids['partner']!,
        connectors: {
          create: [
            { ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 },
            { ocppConnectorId: 2, type: 'CCS2', currentType: 'DC', powerKw: 60 },
          ],
        },
      },
      include: { connectors: { orderBy: { ocppConnectorId: 'asc' } } },
    });
    // `rich`: 10 000 tiyn granted, one finished session for 3 000 (12 kWh), one running.
    const rich = ids['rich']!;
    await ledger.post({ idempotencyKey: 'grant:rich', kind: 'adjustment', entries: grant(rich, 10_000n) });
    const done = await prisma.chargingSession.create({
      data: {
        stationId: station.id,
        connectorId: station.connectors[0]!.id,
        userId: rich,
        idempotencyKey: 'k1',
        idTag: 'T1',
        status: 'completed',
        limitAmount: 3_000n,
        energyWh: 12_000,
        endedAt: new Date(),
      },
    });
    await ledger.post({ idempotencyKey: `session:${done.id}:hold`, kind: 'hold', entries: hold(rich, 3_000n) });
    await ledger.post({
      idempotencyKey: `session:${done.id}:settle`,
      kind: 'capture',
      entries: capture(rich, 3_000n, 3_000n),
    });
    ids['running'] = (
      await prisma.chargingSession.create({
        data: {
          stationId: station.id,
          connectorId: station.connectors[1]!.id,
          activeConnectorId: station.connectors[1]!.id,
          userId: rich,
          idempotencyKey: 'k2',
          idTag: 'T2',
          status: 'charging',
          limitAmount: 1_000n,
          energyWh: 500,
        },
      })
    ).id;
    const jwt = app.get(JwtService);
    adminId = ids['admin']!;
    admin = await jwt.signAsync({ sub: adminId, role: 'admin' });
    accountant = await jwt.signAsync({ sub: ids['accountant'], role: 'accountant' });
    partnerToken = await jwt.signAsync({ sub: ids['partner'], role: 'partner' });
  });

  afterAll(() => app.close());

  it('list: newest first, counts by role, client wallets, balances', async () => {
    const page = (await as(admin).get('/admin/users').expect(200)).body;
    expect(page.total).toBe(6);
    expect(page.counts).toEqual({ client: 2, partner: 2, admin: 1, accountant: 1 });
    expect(page.clientBalances).toBe(7_000); // 10 000 − 3 000 captured
    expect(page.items.map((u: { id: string }) => u.id)).toEqual(
      ['empty', 'rich', 'partnerEmpty', 'partner', 'accountant', 'admin'].map((k) => ids[k]),
    );
    expect(page.items[1]).toMatchObject({
      phone: '+77005590005',
      name: 'Азамат Касымов',
      role: 'client',
      balance: 7_000,
      sessions: 1,
      blocked: false,
      charging: true,
    });
    expect(page.items[4]).toMatchObject({ role: 'accountant', balance: 0, sessions: 0, charging: false });
  });

  it('list: role filter, search by phone digits or name, pages', async () => {
    const ofRole = (await as(admin).get('/admin/users?role=partner').expect(200)).body;
    expect(ofRole.total).toBe(2);
    expect(ofRole.counts.client).toBe(2); // counts ignore the filter
    const byPhone = (await as(admin).get('/admin/users?q=559%2000%2006').expect(200)).body;
    expect(byPhone.items.map((u: { id: string }) => u.id)).toEqual([ids['empty']]);
    const byName = (
      await as(admin)
        .get(`/admin/users?q=${encodeURIComponent('энерджи')}`)
        .expect(200)
    ).body;
    expect(byName.items.map((u: { id: string }) => u.id)).toEqual([ids['partner']]);
    const second = (await as(admin).get('/admin/users?offset=2&limit=2').expect(200)).body;
    expect(second.items.map((u: { id: string }) => u.id)).toEqual([ids['partnerEmpty'], ids['partner']]);
    expect(second.total).toBe(6);
    await as(admin).get('/admin/users?limit=0').expect(400);
    await as(admin).get('/admin/users?limit=1.5').expect(400);
    await as(admin).get('/admin/users?role=root').expect(400);
  });

  it('only admins: the accountant and partners get 403', async () => {
    await as(accountant).get('/admin/users').expect(403);
    await as(partnerToken).get(`/admin/users/${ids['rich']}`).expect(403);
  });

  it('card: totals and the running session; history of sessions', async () => {
    const card = (await as(admin).get(`/admin/users/${ids['rich']}`).expect(200)).body;
    expect(card).toMatchObject({ balance: 7_000, energyWh: 12_500, spent: 3_000, charging: true });
    expect(card.activeSession).toMatchObject({ id: ids['running'], status: 'charging' });
    const empty = (await as(admin).get(`/admin/users/${ids['empty']}`).expect(200)).body;
    expect(empty).toMatchObject({ activeSession: null, energyWh: 0, spent: 0 });
    const history = (await as(admin).get(`/admin/users/${ids['rich']}/sessions`).expect(200)).body;
    expect(history.items).toHaveLength(2);
    await as(admin).get(`/admin/users/${crypto.randomUUID()}`).expect(404);
    await as(admin).get(`/admin/users/${crypto.randomUUID()}/sessions`).expect(404);
  });

  it('create: one account per phone and role; audited', async () => {
    const body = { phone: '+77005590007', role: 'accountant', name: '  Бухгалтер  ' };
    const created = (await as(admin).post('/admin/users', body).expect(201)).body;
    expect(created).toMatchObject({ role: 'accountant', name: 'Бухгалтер', balance: 0, blocked: false });
    expect((await as(admin).post('/admin/users', body).expect(409)).body.code).toBe('user_exists');
    await as(admin)
      .post('/admin/users', { ...body, role: 'client', name: null })
      .expect(201); // same phone, other role
    await as(admin)
      .post('/admin/users', { ...body, phone: '87005590007' })
      .expect(400);
    await as(admin)
      .post('/admin/users', { ...body, name: '   ' })
      .expect(400);
    const audit = await prisma.auditLog.findFirstOrThrow({ where: { entityId: created.id } });
    expect(audit).toMatchObject({
      actorId: adminId,
      action: 'user.create',
      after: { role: 'accountant', name: 'Бухгалтер' },
    });
  });

  it('block: refresh tokens revoked and refused; unblock; never yourself', async () => {
    const token = 'rt-empty';
    await prisma.refreshToken.create({
      data: {
        userId: ids['empty']!,
        tokenHash: createHash('sha256').update(token).digest('hex'),
        familyId: crypto.randomUUID(),
        expiresAt: new Date(Date.now() + 3600_000),
      },
    });
    const blocked = (await as(admin).put(`/admin/users/${ids['empty']}`, { name: 'Нурлан', blocked: true }).expect(200))
      .body;
    expect(blocked).toMatchObject({ name: 'Нурлан', blocked: true });
    await http().post('/v1/auth/refresh').send({ refreshToken: token }).expect(401);
    const audit = await prisma.auditLog.findFirstOrThrow({ where: { entityId: ids['empty']!, action: 'user.update' } });
    expect(audit).toMatchObject({ before: { name: null, blocked: false }, after: { name: 'Нурлан', blocked: true } });
    await as(admin).put(`/admin/users/${ids['empty']}`, { name: null, blocked: false }).expect(200);
    const self = await as(admin).put(`/admin/users/${adminId}`, { name: 'Rin', blocked: true }).expect(409);
    expect(self.body.code).toBe('cannot_change_self');
    await as(admin).put(`/admin/users/${ids['empty']}`, { blocked: true }).expect(400); // name is required
  });

  it('delete: refused with money, partner history or yourself; else gone, sessions kept', async () => {
    const code = async (id: string) => (await as(admin).delete(`/admin/users/${id}`).expect(409)).body.code;
    expect(await code(ids['rich']!)).toBe('balance_not_zero');
    expect(await code(ids['partner']!)).toBe('partner_has_history');
    expect(await code(adminId)).toBe('cannot_change_self');
    await as(admin).delete(`/admin/users/${ids['partnerEmpty']}`).expect(204);
    await as(admin).delete(`/admin/users/${ids['empty']}`).expect(204);
    await as(admin).delete(`/admin/users/${ids['empty']}`).expect(404);
    const audit = await prisma.auditLog.findFirstOrThrow({ where: { entityId: ids['empty']!, action: 'user.delete' } });
    expect(audit.before).toEqual({ role: 'client', name: null }); // no phone in the audit
  });
});
