import { randomUUID } from 'node:crypto';
import type { SessionRefund } from '@prisma/client';
import type { LedgerService } from '../ledger/ledger.service';
import type { RealtimeService } from '../realtime/realtime.service';
import type { RefundOutcome, RefundsRepository } from './refunds.repository';
import { RefundsService } from './refunds.service';

const session = randomUUID();
const row = (amount: bigint): SessionRefund => ({
  id: randomUUID(),
  sessionId: session,
  idempotencyKey: 'k',
  amount,
  reason: 'r',
  actorId: 'a',
  createdAt: new Date('2026-12-24T10:00:00Z'),
});

function setup(outcome: RefundOutcome, existing: SessionRefund | null = null) {
  const posted: unknown[] = [];
  const repo = {
    findByKey: jest.fn(async () => existing),
    refunded: jest.fn(async () => 1_000n),
    refund: jest.fn(async (_req, post: (tx: unknown, userId: string, id: string) => Promise<unknown>) => {
      if (outcome.ok) await post({}, 'u1', outcome.row.id);
      return outcome;
    }),
  } as unknown as RefundsRepository;
  const ledger = { post: jest.fn(async (p: unknown) => posted.push(p)) } as unknown as LedgerService;
  const walletChanged = jest.fn();
  const service = new RefundsService(repo, ledger, { walletChanged } as unknown as RealtimeService);
  return { service, repo, posted, walletChanged };
}

describe('RefundsService', () => {
  const input = { sessionId: session, amount: 1_000, reason: ' причина ' };

  it('posts revenue → wallet under `refund:<id>` with the trimmed reason', async () => {
    const done = row(1_000n);
    const { service, repo, posted, walletChanged } = setup({ ok: true, row: done, refunded: 1_000n });
    expect(await service.create('a', randomUUID(), input)).toMatchObject({
      id: done.id,
      amount: 1_000,
      refunded: 1_000,
    });
    expect(walletChanged).toHaveBeenCalledWith('u1');
    expect(jest.mocked(repo.refund).mock.calls[0]![0]).toMatchObject({ reason: 'причина', amount: 1_000n });
    expect(posted).toEqual([
      {
        idempotencyKey: `refund:${done.id}`,
        kind: 'refund',
        entries: [
          { account: 'revenue', amount: -1_000n },
          { account: 'user_wallet:u1', amount: 1_000n },
        ],
      },
    ]);
  });

  it('maps refusals to stable codes', async () => {
    for (const [code, status] of [
      ['not_found', 404],
      ['session_not_refundable', 409],
      ['refund_exceeds_cost', 409],
    ] as const) {
      const { service } = setup({ ok: false, code });
      await expect(service.create('a', randomUUID(), input)).rejects.toMatchObject({ code, status });
    }
  });

  it('a repeated key returns the first refund; another body under it is a conflict', async () => {
    const first = row(1_000n);
    const { service, repo } = setup({ ok: false, code: 'not_found' }, first);
    expect(await service.create('a', randomUUID(), input)).toMatchObject({ id: first.id, refunded: 1_000 });
    expect(repo.refund).not.toHaveBeenCalled();
    await expect(service.create('a', randomUUID(), { ...input, amount: 5 })).rejects.toMatchObject({
      code: 'idempotency_conflict',
    });
  });

  it('refuses a missing or malformed key and a blank reason before touching anything', async () => {
    const { service, repo } = setup({ ok: false, code: 'not_found' });
    for (const [key, reason] of [
      [undefined, 'r'],
      ['nope', 'r'],
      [randomUUID(), '  '],
    ] as const) {
      await expect(service.create('a', key, { ...input, reason })).rejects.toMatchObject({ code: 'validation_failed' });
    }
    expect(repo.findByKey).not.toHaveBeenCalled();
  });
});
