import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';
import { LedgerService } from '../src/ledger/ledger.service';
import { capture, type Entry, grant, hold, release, topup } from '../src/ledger/postings';

/** Spec wallet-payments: GET /wallet and /wallet/transactions straight from the ledger. */
describe('/wallet (e2e)', () => {
  let app: NestExpressApplication;
  let ledger: LedgerService;
  let alice: string;
  let aliceId: string;
  let bob: string;
  let partner: string;
  const S1 = '11111111-1111-4111-8111-111111111111';
  const S2 = '22222222-2222-4222-8222-222222222222';
  const http = () => request(app.getHttpServer());
  const get = (token: string, path: string) => http().get(`/v1${path}`).set('Authorization', `Bearer ${token}`);
  const post = (idempotencyKey: string, kind: Parameters<LedgerService['post']>[0]['kind'], entries: Entry[]) =>
    ledger.post({ idempotencyKey, kind, entries });

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await moduleRef.get<Redis>(REDIS).flushdb();
    await app.init();
    const prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
    await prisma.$executeRawUnsafe('TRUNCATE ledger_entries, ledger_transactions');
    aliceId = (await prisma.user.create({ data: { phone: '+77005570001', role: 'client' } })).id;
    const bobId = (await prisma.user.create({ data: { phone: '+77005570002', role: 'client' } })).id;
    const jwt = app.get(JwtService);
    alice = await jwt.signAsync({ sub: aliceId, role: 'client' });
    bob = await jwt.signAsync({ sub: bobId, role: 'client' });
    partner = await jwt.signAsync({ sub: crypto.randomUUID(), role: 'partner' });
    ledger = app.get(LedgerService);

    // Alice: Kaspi 5 000 ₸, a finished session (hold 1 000, cost 400), a cancelled one (hold back), one running.
    await post('kaspi:k1', 'topup', topup(aliceId, 500_000n, 'kaspi'));
    await post(`session:${S1}:hold`, 'hold', hold(aliceId, 100_000n));
    await post(`session:${S1}:settle`, 'capture', capture(aliceId, 100_000n, 40_000n));
    await post(`session:${S2}:hold`, 'hold', hold(aliceId, 50_000n));
    await post(`session:${S2}:settle`, 'release', release(aliceId, 50_000n));
    await post('session:running:hold', 'hold', hold(aliceId, 30_000n));
    await post('grant:b', 'adjustment', grant(bobId, 7_000n));
  });

  afterAll(() => app.close());

  it('balance and held come from the ledger', async () => {
    expect((await get(alice, '/wallet').expect(200)).body).toEqual({ balance: 430_000, held: 30_000 });
    expect((await get(bob, '/wallet').expect(200)).body).toEqual({ balance: 7_000, held: 0 });
  });

  it('history: money changes only, newest first; a session is one charge, holds are not shown', async () => {
    const { body } = await get(alice, '/wallet/transactions').expect(200);
    expect(body.nextCursor).toBeNull();
    expect(body.items).toEqual([
      expect.objectContaining({ type: 'charging', amount: -40_000, sessionId: S1, method: null }),
      expect.objectContaining({ type: 'topup', amount: 500_000, method: 'kaspi', sessionId: null }),
    ]);
  });

  it('pages of 20 by cursor; own rows only', async () => {
    for (let i = 0; i < 21; i++) await post(`grant:a${i}`, 'adjustment', grant(aliceId, 100n));
    const first = (await get(alice, '/wallet/transactions').expect(200)).body;
    expect(first.items).toHaveLength(20);
    expect(first.items.every((t: { type: string }) => t.type === 'adjustment')).toBe(true);
    const second = (await get(alice, `/wallet/transactions?cursor=${first.nextCursor}`).expect(200)).body;
    expect(second.items.map((t: { type: string }) => t.type)).toEqual(['adjustment', 'charging', 'topup']);
    expect(second.nextCursor).toBeNull();
    expect((await get(bob, '/wallet/transactions').expect(200)).body.items).toEqual([
      expect.objectContaining({ type: 'adjustment', amount: 7_000 }),
    ]);
  });

  it('client only; a bad cursor is 400', async () => {
    await http().get('/v1/wallet').expect(401);
    await get(partner, '/wallet').expect(403);
    await get(partner, '/wallet/transactions').expect(403);
    await get(alice, '/wallet/transactions?cursor=nope').expect(400);
  });
});
