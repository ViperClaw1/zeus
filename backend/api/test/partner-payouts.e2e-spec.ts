import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { account, partnerShare } from '../src/ledger/postings';

/** Spec partner-mode: manual payouts reduce partner_payable, never below 0; partner sees only own. */
describe('partner payouts (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let ledger: LedgerService;
  let admin: string;
  let partnerA: string;
  let partnerAId: string;
  let partnerB: string;
  let clientId: string;
  let client: string;

  const http = (token: string, method: 'get' | 'post', path: string) =>
    request(app.getHttpServer())[method](`/v1${path}`).set('Authorization', `Bearer ${token}`);
  const payouts = (id: string) => `/admin/partners/${id}/payouts`;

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
    const [adm, a, b, driver] = await Promise.all([
      user('+77005560001', 'admin'),
      user('+77005560002', 'partner'),
      user('+77005560003', 'partner'),
      user('+77005560004', 'client'),
    ]);
    // A closed month owes partner A 200 000 ₸.
    await ledger.post({
      idempotencyKey: 'partner:s1:2026-11:share',
      kind: 'partner_share',
      entries: partnerShare(a.id, 20_000_000n),
    });
    const jwt = app.get(JwtService);
    partnerAId = a.id;
    clientId = driver.id;
    admin = await jwt.signAsync({ sub: adm.id, role: 'admin' });
    partnerA = await jwt.signAsync({ sub: a.id, role: 'partner' });
    partnerB = await jwt.signAsync({ sub: b.id, role: 'partner' });
    client = await jwt.signAsync({ sub: driver.id, role: 'client' });
  });

  afterAll(() => app.close());

  it('records a payout: partner_payable → partner_payouts, owed shrinks, audited', async () => {
    const body = { amount: 15_000_000, reference: 'ПП-101', paidOn: '2026-12-05' };
    const res = (await http(admin, 'post', payouts(partnerAId)).send(body).expect(201)).body;
    expect(res).toMatchObject({
      owed: 5_000_000,
      items: [{ amount: 15_000_000, reference: 'ПП-101', paidOn: '2026-12-05' }],
    });
    expect(await ledger.balance(account.partnerPayable(partnerAId))).toBe(5_000_000n);
    expect(await ledger.balance(account.partnerPayouts)).toBe(15_000_000n);
    expect(await prisma.auditLog.count({ where: { entityId: partnerAId, action: 'payout.record' } })).toBe(1);
  });

  it('refuses more than owed and a repeated payment order; nothing posted', async () => {
    const over = { amount: 5_000_001, reference: 'ПП-102', paidOn: '2026-12-06' };
    expect((await http(admin, 'post', payouts(partnerAId)).send(over).expect(409)).body.code).toBe(
      'payout_exceeds_owed',
    );
    const dup = { amount: 1, reference: 'ПП-101', paidOn: '2026-12-06' };
    expect((await http(admin, 'post', payouts(partnerAId)).send(dup).expect(409)).body.code).toBe('payout_duplicate');
    expect(await ledger.balance(account.partnerPayable(partnerAId))).toBe(5_000_000n);
    expect(await prisma.partnerPayout.count()).toBe(1);
  });

  it('validation; unknown or non-partner id → 404', async () => {
    const ok = { amount: 1, reference: 'ПП-103', paidOn: '2026-12-07' };
    for (const bad of [
      { ...ok, amount: 0 },
      { ...ok, amount: 1.5 },
      { ...ok, reference: '' },
      { ...ok, paidOn: '07.12.2026' },
    ]) {
      await http(admin, 'post', payouts(partnerAId)).send(bad).expect(400);
    }
    await http(admin, 'post', payouts(crypto.randomUUID())).send(ok).expect(404);
    await http(admin, 'get', payouts(clientId)).expect(404);
  });

  it('partner sees only own payouts; another partner nothing; client and partner on admin route 403 (rule 3)', async () => {
    expect((await http(partnerA, 'get', '/partner/payouts').expect(200)).body).toMatchObject({
      owed: 5_000_000,
      items: [{ reference: 'ПП-101' }],
    });
    expect((await http(partnerB, 'get', '/partner/payouts').expect(200)).body).toEqual({ owed: 0, items: [] });
    await http(client, 'get', '/partner/payouts').expect(403);
    await http(partnerA, 'get', payouts(partnerAId)).expect(403);
  });
});
