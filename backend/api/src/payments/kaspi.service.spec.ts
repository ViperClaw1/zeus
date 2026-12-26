import type { KaspiPayment, Prisma } from '@prisma/client';
import type { LedgerService } from '../ledger/ledger.service';
import type { RealtimeService } from '../realtime/realtime.service';
import { toXml } from './kaspi.controller';
import type { KaspiRepository } from './kaspi.repository';
import { KaspiService, tiyn } from './kaspi.service';

const USER = '11111111-1111-4111-8111-111111111111';
const PHONE = '77001234567';

function setup({ raceLost = false } = {}) {
  const rows: KaspiPayment[] = [];
  const posted: Parameters<LedgerService['post']>[0][] = [];
  const winner = (d: Prisma.KaspiPaymentUncheckedCreateInput): KaspiPayment =>
    ({ id: BigInt(rows.length + 1), createdAt: new Date(0), userId: null, ...d }) as KaspiPayment;
  const repo = {
    findByTxn: jest.fn(async (t: string) => rows.find((r) => r.txnId === t) ?? null),
    findClient: jest.fn(async (phone: string) => (phone === `+${PHONE}` ? USER : null)),
    create: jest.fn(async (d: Prisma.KaspiPaymentUncheckedCreateInput, post: (tx: never) => Promise<unknown>) => {
      if (raceLost) {
        rows.push(winner(d)); // another request inserted it between our read and our insert
        return null;
      }
      await post({} as never);
      const row = winner(d);
      rows.push(row);
      return row;
    }),
  };
  const ledger = {
    post: jest.fn(async (p: (typeof posted)[0]) => (posted.push(p), { transactionId: 'x', created: true })),
  };
  const walletChanged = jest.fn();
  const service = new KaspiService(
    repo as unknown as KaspiRepository,
    ledger as unknown as LedgerService,
    { walletChanged } as unknown as RealtimeService,
  );
  return { service, rows, posted, walletChanged };
}

const pay = (txn_id: string, sum = '500.00', account = PHONE) => ({
  command: 'pay',
  txn_id,
  account,
  sum,
  txn_date: '20261225120005',
});

describe('KaspiService (spec wallet-payments «Kaspi»)', () => {
  it('check: a client phone → 0, anything else → 1; the placeholder sum is ignored', async () => {
    const { service } = setup();
    const check = (account: string) => service.handle({ command: 'check', txn_id: '1', account, sum: '0.00' });
    expect(await check(PHONE)).toEqual({ txnId: '1', result: 0, comment: '' });
    expect((await check('77000000000')).result).toBe(1);
    expect((await check('+77001234567')).result).toBe(1); // our regex: digits only
  });

  it('pay: one row and one topup posting kaspi_clearing → wallet with key kaspi:<txn_id>', async () => {
    const { service, posted, walletChanged } = setup();
    expect(await service.handle(pay('42'))).toEqual({
      txnId: '42',
      result: 0,
      prvTxn: '1',
      sum: '500.00',
      comment: 'OK',
    });
    expect(walletChanged).toHaveBeenCalledWith(USER);
    expect(posted).toEqual([
      {
        idempotencyKey: 'kaspi:42',
        kind: 'topup',
        entries: [
          { account: 'kaspi_clearing', amount: -50_000n },
          { account: `user_wallet:${USER}`, amount: 50_000n },
        ],
      },
    ]);
  });

  it('a repeated txn_id answers the first result and posts nothing, even with another sum', async () => {
    const { service, posted } = setup();
    const first = await service.handle(pay('42'));
    expect(await service.handle(pay('42', '900.00'))).toEqual(first);
    expect(posted).toHaveLength(1);
  });

  it('a concurrent pay that lost the unique race answers from the winner row', async () => {
    const { service, posted } = setup({ raceLost: true });
    expect(await service.handle(pay('7'))).toMatchObject({ result: 0, prvTxn: '1', sum: '500.00' });
    expect(posted).toHaveLength(0);
  });

  it('errors: unknown account → 1; bad or out-of-range sum, bad date, command or txn_id → 5; nothing posted', async () => {
    const { service, posted } = setup();
    expect((await service.handle(pay('1', '500.00', '77000000000'))).result).toBe(1);
    for (const sum of ['99.99', '200000.01', '1e3', '-5.00', ''])
      expect((await service.handle(pay('2', sum))).result).toBe(5);
    expect((await service.handle({ ...pay('3'), txn_date: '2026-12-25' })).result).toBe(5);
    expect((await service.handle({ ...pay('4'), command: 'refund' })).result).toBe(5);
    expect(await service.handle({ ...pay('x') })).toMatchObject({ txnId: '', result: 5 });
    expect(posted).toHaveLength(0);
  });

  it('sums are tiyn without floats', () => {
    expect(tiyn('500.00')).toBe(50_000n);
    expect(tiyn('0.5')).toBe(50n);
    expect(tiyn('123')).toBe(12_300n);
    expect(tiyn('1.234')).toBeNull();
  });

  it('XML: protocol elements in order, missing ones left out, text escaped', () => {
    expect(toXml({ txnId: '1', result: 0, prvTxn: '2', sum: '5.00', comment: 'OK' })).toBe(
      '<?xml version="1.0" encoding="UTF-8"?><response><txn_id>1</txn_id><prv_txn>2</prv_txn><sum>5.00</sum><result>0</result><comment>OK</comment></response>',
    );
    expect(toXml({ txnId: '1', result: 5, comment: 'a<b' })).toContain('<result>5</result><comment>a&lt;b</comment>');
  });
});
