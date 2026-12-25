import { toApi } from './wallet.service';

const row = (kind: string, idempotencyKey: string, amount: bigint, receiptUrl: string | null = null) =>
  toApi({ id: 'T', kind: kind as never, idempotencyKey, createdAt: new Date(0), amount, receiptUrl });
const S = '7b1f0f4e-8a4c-4a56-9b8e-2f9d6c1a3e10';

describe('wallet history row', () => {
  it('maps ledger kinds and keys to the client view', () => {
    expect(row('topup', 'kaspi:123', 500_000n)).toMatchObject({ type: 'topup', method: 'kaspi', amount: 500_000 });
    expect(row('topup', 'acq:p-9', 100_000n)).toMatchObject({ type: 'topup', method: 'card', sessionId: null });
    expect(row('capture', `session:${S}:settle`, -10_668n)).toMatchObject({
      type: 'charging',
      sessionId: S,
      method: null,
      amount: -10_668,
    });
    expect(row('refund', 'refund:r1', 5_000n)).toMatchObject({ type: 'refund', sessionId: null, method: null });
    expect(row('adjustment', 'grant:x', 100_000n)).toMatchObject({ type: 'adjustment', method: null });
    expect(row('capture', `session:${S}:settle`, -1n, 'https://r/1')).toMatchObject({ receiptUrl: 'https://r/1' });
    expect(row('topup', 'kaspi:1', 1n, 'https://r/1')).toMatchObject({ receiptUrl: null });
  });
});
