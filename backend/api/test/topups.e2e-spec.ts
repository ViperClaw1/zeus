import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';

/** Spec wallet-payments: card top-ups with the fake acquirer (ADR-0018), money only via the ledger. */
describe('/wallet/topups, /wallet/cards (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let alice: string;
  let aliceId: string;
  let bob: string;
  let partner: string;
  const http = () => request(app.getHttpServer());
  const auth = (token: string) => ({ Authorization: `Bearer ${token}` });
  const topup = (token: string, key: string, body: object) =>
    http().post('/v1/wallet/topups').set(auth(token)).set('Idempotency-Key', key).send(body);
  const key = () => crypto.randomUUID();

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await moduleRef.get<Redis>(REDIS).flushdb();
    await app.init();
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
    aliceId = (await prisma.user.create({ data: { phone: '+77005580001', role: 'client' } })).id;
    const bobId = (await prisma.user.create({ data: { phone: '+77005580002', role: 'client' } })).id;
    const jwt = app.get(JwtService);
    alice = await jwt.signAsync({ sub: aliceId, role: 'client' });
    bob = await jwt.signAsync({ sub: bobId, role: 'client' });
    partner = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'partner' });
  });

  afterAll(() => app.close());

  it('new card, saved: money on the balance, «Пополнение картой» in history, card in the list', async () => {
    const { body } = await topup(alice, key(), { amount: 500_000, saveCard: true }).expect(201);
    expect(body).toMatchObject({ status: 'succeeded', amount: 500_000 });
    expect(body).not.toHaveProperty('redirectUrl');
    expect((await http().get('/v1/wallet').set(auth(alice)).expect(200)).body.balance).toBe(500_000);
    const history = (await http().get('/v1/wallet/transactions').set(auth(alice)).expect(200)).body.items;
    expect(history).toEqual([expect.objectContaining({ type: 'topup', method: 'card', amount: 500_000 })]);
    const cards = (await http().get('/v1/wallet/cards').set(auth(alice)).expect(200)).body;
    expect(cards).toEqual([{ id: expect.any(String), brand: 'visa', last4: '4242', bankName: null }]);
    expect((await http().get(`/v1/wallet/topups/${body.topupId}`).set(auth(alice)).expect(200)).body).toEqual(body);
  });

  it('the same Idempotency-Key twice → one topup, one posting; another body → 409', async () => {
    const k = key();
    const first = (await topup(alice, k, { amount: 100_000 }).expect(201)).body;
    expect((await topup(alice, k, { amount: 100_000 }).expect(201)).body).toEqual(first);
    expect((await topup(alice, k, { amount: 200_000 }).expect(409)).body.code).toBe('idempotency_conflict');
    expect(await prisma.ledgerTransaction.count({ where: { idempotencyKey: `acq:${first.topupId}` } })).toBe(1);
    expect((await http().get('/v1/wallet').set(auth(alice)).expect(200)).body.balance).toBe(600_000);
  });

  it('saved card pays; declined amount → failed, balance unchanged', async () => {
    const [card] = (await http().get('/v1/wallet/cards').set(auth(alice)).expect(200)).body;
    await topup(alice, key(), { amount: 50_000, savedCardId: card.id }).expect(201);
    const declined = (await topup(alice, key(), { amount: 131_300 }).expect(201)).body;
    expect(declined).toMatchObject({ status: 'failed', failureCode: 'declined' });
    expect((await http().get('/v1/wallet').set(auth(alice)).expect(200)).body.balance).toBe(650_000);
  });

  it('bad input: no key 400, out of range 400 amount_out_of_range, unknown card 404', async () => {
    await http().post('/v1/wallet/topups').set(auth(alice)).send({ amount: 500_000 }).expect(400);
    expect((await topup(alice, key(), { amount: 9_999 }).expect(400)).body.code).toBe('amount_out_of_range');
    expect((await topup(alice, key(), { amount: 1.5 }).expect(400)).body.code).toBe('validation_failed');
    const missing = { amount: 500_000, savedCardId: crypto.randomUUID() };
    expect((await topup(alice, key(), missing).expect(404)).body.code).toBe('card_not_found');
  });

  it("isolation: Bob sees neither Alice's topup nor her card, and cannot pay with it", async () => {
    const t = (await topup(alice, key(), { amount: 100_000 }).expect(201)).body;
    const [card] = (await http().get('/v1/wallet/cards').set(auth(alice)).expect(200)).body;
    await http().get(`/v1/wallet/topups/${t.topupId}`).set(auth(bob)).expect(404);
    expect((await http().get('/v1/wallet/cards').set(auth(bob)).expect(200)).body).toEqual([]);
    expect((await topup(bob, key(), { amount: 100_000, savedCardId: card.id }).expect(404)).body.code).toBe(
      'card_not_found',
    );
    await http().delete(`/v1/wallet/cards/${card.id}`).set(auth(bob)).expect(404);
  });

  it('delete card: 204, gone from the list, topups keep their history', async () => {
    const [card] = (await http().get('/v1/wallet/cards').set(auth(alice)).expect(200)).body;
    await http().delete(`/v1/wallet/cards/${card.id}`).set(auth(alice)).expect(204);
    expect((await http().get('/v1/wallet/cards').set(auth(alice)).expect(200)).body).toEqual([]);
    await http().delete(`/v1/wallet/cards/${card.id}`).set(auth(alice)).expect(404);
    expect(await prisma.topup.count({ where: { userId: aliceId, status: 'succeeded' } })).toBe(4);
  });

  it('401 without a token, 403 for a partner', async () => {
    await http().get('/v1/wallet/cards').expect(401);
    await topup(partner, key(), { amount: 100_000 }).expect(403);
    await http().get('/v1/wallet/cards').set(auth(partner)).expect(403);
  });
});
