import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { account } from '../src/ledger/postings';

/** Spec wallet-payments «Kaspi»: GET /payments/kaspi, check and pay. Allowed IPs — test/global-setup.js. */
describe('/payments/kaspi (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let ledger: LedgerService;
  let aliceId: string;
  let alice: string;
  const http = () => request(app.getHttpServer());
  const kaspi = (q: Record<string, string>, ip?: string) => {
    const req = http().get('/v1/payments/kaspi').query(q);
    return ip ? req.set('X-Forwarded-For', ip) : req; // loopback is a trusted proxy, as Caddy is
  };
  const pay = (txn_id: string, sum = '1500.00', acc = '77005580001') =>
    kaspi({ command: 'pay', txn_id, account: acc, sum, txn_date: '20261225120005' });
  const field = (xml: string, name: string) => new RegExp(`<${name}>([^<]*)</${name}>`).exec(xml)?.[1];

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    ledger = app.get(LedgerService);
    await prisma.$executeRawUnsafe('TRUNCATE kaspi_payments, users CASCADE');
    aliceId = (await prisma.user.create({ data: { phone: '+77005580001', role: 'client' } })).id;
    await prisma.user.create({ data: { phone: '+77005580002', role: 'partner' } });
    await prisma.user.create({ data: { phone: '+77005580003', role: 'client', blockedAt: new Date() } });
    alice = await app.get(JwtService).signAsync({ sub: aliceId, role: 'client' });
  });

  afterAll(() => app.close());

  it('check: a client → 0; unknown, partner-only or blocked number → 1; XML, HTTP 200', async () => {
    const res = await kaspi({ command: 'check', txn_id: '100', account: '77005580001', sum: '0.00' }).expect(200);
    expect(res.headers['content-type']).toMatch(/^application\/xml/);
    expect(res.text).toBe(
      '<?xml version="1.0" encoding="UTF-8"?><response><txn_id>100</txn_id><result>0</result><comment></comment></response>',
    );
    for (const acc of ['77005589999', '77005580002', '77005580003']) {
      const { text } = await kaspi({ command: 'check', txn_id: '101', account: acc, sum: '0.00' }).expect(200);
      expect(field(text, 'result')).toBe('1');
    }
  });

  it('pay twice with one txn_id → one posting, the same answer; the wallet shows «Пополнение · Kaspi»', async () => {
    const first = (await pay('200').expect(200)).text;
    expect(field(first, 'result')).toBe('0');
    expect(field(first, 'sum')).toBe('1500.00');
    expect(field(first, 'prv_txn')).toMatch(/^\d+$/);
    expect((await pay('200', '9000.00').expect(200)).text).toBe(first);

    expect(await prisma.kaspiPayment.count({ where: { txnId: '200' } })).toBe(1);
    expect(await ledger.balance(account.wallet(aliceId))).toBe(150_000n);
    const { body } = await http().get('/v1/wallet/transactions').set('Authorization', `Bearer ${alice}`).expect(200);
    expect(body.items).toEqual([expect.objectContaining({ type: 'topup', amount: 150_000, method: 'kaspi' })]);
  });

  it('parallel pays with one txn_id → one posting', async () => {
    const answers = await Promise.all([pay('300'), pay('300'), pay('300')]);
    expect(new Set(answers.map((r) => r.text)).size).toBe(1);
    expect(await ledger.balance(account.wallet(aliceId))).toBe(300_000n);
  });

  it('refused without money moving: unknown account → 1, sum out of range or malformed → 5', async () => {
    expect(field((await pay('400', '1500.00', '77005589999')).text, 'result')).toBe('1');
    expect(field((await pay('401', '99.99')).text, 'result')).toBe('5');
    expect(field((await pay('402', '200000.01')).text, 'result')).toBe('5');
    expect(field((await kaspi({ command: 'pay', txn_id: '403', account: '77005580001' })).text, 'result')).toBe('5');
    expect(await prisma.kaspiPayment.count({ where: { txnId: { in: ['400', '401', '402', '403'] } } })).toBe(0);
    expect(await ledger.balance(account.wallet(aliceId))).toBe(300_000n);
  });

  it('a call from an IP outside KASPI_ALLOWED_IPS → 403, nothing posted', async () => {
    await kaspi(
      { command: 'pay', txn_id: '500', account: '77005580001', sum: '1500.00', txn_date: '20261225120005' },
      '203.0.113.7',
    ).expect(403);
    expect(await prisma.kaspiPayment.count({ where: { txnId: '500' } })).toBe(0);
  });

  it('extra data1…dataN params are accepted', async () => {
    const { text } = await kaspi({
      command: 'check',
      txn_id: '600',
      account: '77005580001',
      sum: '0.00',
      data1: 'x',
    }).expect(200);
    expect(field(text, 'result')).toBe('0');
  });
});
