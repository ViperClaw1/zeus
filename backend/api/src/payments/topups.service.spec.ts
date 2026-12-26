import type { Prisma, SavedCard, Topup } from '@prisma/client';
import { ProblemException } from '../common/problem';
import type { LedgerService } from '../ledger/ledger.service';
import type { RealtimeService } from '../realtime/realtime.service';
import { type AcquirerProvider, type ChargeResult, FakeAcquirer } from './providers/acquirer.provider';
import type { TopupsRepository } from './topups.repository';
import { TopupsService } from './topups.service';

const USER = '11111111-1111-4111-8111-111111111111';
const KEY = '22222222-2222-4222-8222-222222222222';
const CARD = '33333333-3333-4333-8333-333333333333';

function setup(acquirer: AcquirerProvider | null = new FakeAcquirer()) {
  const rows: Topup[] = [];
  const cards: SavedCard[] = [
    {
      id: CARD,
      userId: USER,
      provider: 'fake',
      token: 'tok',
      brand: 'visa',
      last4: '1111',
      bankName: null,
      createdAt: new Date(),
    },
  ];
  const posted: Parameters<LedgerService['post']>[0][] = [];
  const repo = {
    findByKey: jest.fn(
      async (u: string, k: string) => rows.find((r) => r.userId === u && r.idempotencyKey === k) ?? null,
    ),
    findOwn: jest.fn(async (u: string, id: string) => rows.find((r) => r.userId === u && r.id === id) ?? null),
    create: jest.fn(async (d: Prisma.TopupUncheckedCreateInput) => {
      const row = {
        id: `t${rows.length}`,
        status: 'pending',
        providerRef: null,
        redirectUrl: null,
        failureCode: null,
        createdAt: new Date(0),
        completedAt: null,
        savedCardId: null,
        saveCard: false,
        ...d,
      } as Topup;
      rows.push(row);
      return row;
    }),
    complete: jest.fn(async (t: Topup, o: ChargeResult, post: (tx: never) => Promise<unknown>) => {
      if (o.status === 'succeeded') await post({} as never);
      Object.assign(t, { status: o.status, failureCode: o.status === 'failed' ? o.failureCode : null });
      return t;
    }),
    findCard: jest.fn(async (u: string, id: string) => cards.find((c) => c.userId === u && c.id === id) ?? null),
  };
  const ledger = {
    post: jest.fn(async (p: (typeof posted)[0]) => (posted.push(p), { transactionId: 'x', created: true })),
  };
  const walletChanged = jest.fn();
  const service = new TopupsService(
    repo as unknown as TopupsRepository,
    ledger as unknown as LedgerService,
    { walletChanged } as unknown as RealtimeService,
    acquirer,
  );
  return { service, rows, posted, repo, walletChanged };
}

const code = async (p: Promise<unknown>) => {
  try {
    await p;
    return 'ok';
  } catch (e) {
    return e instanceof ProblemException ? e.code : String(e);
  }
};

describe('TopupsService.create', () => {
  it('fake acquirer: succeeded, one balanced ledger posting with key acq:<id>', async () => {
    const { service, posted, walletChanged } = setup();
    const t = await service.create(USER, KEY, { amount: 500_000 });
    expect(t).toMatchObject({ status: 'succeeded', amount: 500_000 });
    expect(walletChanged).toHaveBeenCalledWith(USER);
    expect(posted).toHaveLength(1);
    expect(posted[0]).toMatchObject({ idempotencyKey: `acq:${t.topupId}`, kind: 'topup' });
    expect(posted[0]!.entries.reduce((s, e) => s + e.amount, 0n)).toBe(0n);
    expect(posted[0]!.entries).toContainEqual({ account: `user_wallet:${USER}`, amount: 500_000n });
  });

  it('a retry with the same key returns the same topup and posts nothing more', async () => {
    const { service, posted } = setup();
    const first = await service.create(USER, KEY, { amount: 500_000 });
    expect(await service.create(USER, KEY, { amount: 500_000 })).toEqual(first);
    expect(posted).toHaveLength(1);
  });

  it('the same key with another body → 409 idempotency_conflict', async () => {
    const { service } = setup();
    await service.create(USER, KEY, { amount: 500_000 });
    expect(await code(service.create(USER, KEY, { amount: 600_000 }))).toBe('idempotency_conflict');
    expect(await code(service.create(USER, KEY, { amount: 500_000, saveCard: true }))).toBe('idempotency_conflict');
  });

  it('declined by the acquirer → failed, no money', async () => {
    const { service, posted } = setup();
    const t = await service.create(USER, KEY, { amount: Number(FakeAcquirer.DECLINED_AMOUNT) });
    expect(t).toMatchObject({ status: 'failed', failureCode: 'declined' });
    expect(posted).toHaveLength(0);
  });

  it('validates key, range, card and acquirer before any row', async () => {
    const { service, repo } = setup();
    expect(await code(service.create(USER, undefined, { amount: 500_000 }))).toBe('validation_failed');
    expect(await code(service.create(USER, 'nope', { amount: 500_000 }))).toBe('validation_failed');
    expect(await code(service.create(USER, KEY, { amount: 9_999 }))).toBe('amount_out_of_range');
    expect(await code(service.create(USER, KEY, { amount: 20_000_001 }))).toBe('amount_out_of_range');
    const foreign = '44444444-4444-4444-8444-444444444444';
    expect(await code(service.create(USER, KEY, { amount: 500_000, savedCardId: foreign }))).toBe('card_not_found');
    expect(await code(setup(null).service.create(USER, KEY, { amount: 500_000 }))).toBe('payments_unavailable');
    expect(repo.create).not.toHaveBeenCalled();
  });

  it('a saved card is charged by its token; saveCard is ignored with it', async () => {
    const acquirer = new FakeAcquirer();
    const charge = jest.spyOn(acquirer, 'charge');
    const { service, rows } = setup(acquirer);
    await service.create(USER, KEY, { amount: 500_000, savedCardId: CARD, saveCard: true });
    expect(charge).toHaveBeenCalledWith(expect.objectContaining({ cardToken: 'tok', saveCard: false }));
    expect(rows[0]).toMatchObject({ savedCardId: CARD, saveCard: false });
  });
});

describe('FakeAcquirer', () => {
  it('saves a new card only when asked', async () => {
    const fake = new FakeAcquirer();
    expect(await fake.charge({ topupId: 't', amount: 100_000n, saveCard: false })).not.toHaveProperty('card');
    expect(await fake.charge({ topupId: 't', amount: 100_000n, saveCard: true })).toMatchObject({
      status: 'succeeded',
      card: { brand: 'visa', last4: '4242' },
    });
    expect(await fake.charge({ topupId: 't', amount: 100_000n, cardToken: 'x', saveCard: true })).not.toHaveProperty(
      'card',
    );
  });
});
