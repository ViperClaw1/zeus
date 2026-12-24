import fc from 'fast-check';
import {
  assertBalanced,
  capture,
  charge,
  hold,
  nonNegative,
  partnerPayout,
  partnerShare,
  refund,
  release,
  topup,
  UnbalancedPostingError,
  type Entry,
} from './postings';

const sum = (es: Entry[]) => es.reduce((s, e) => s + e.amount, 0n);
const tiyn = fc.bigInt({ min: 1n, max: 10n ** 12n });

describe('postings', () => {
  it('every builder sums to 0 with >= 2 non-zero entries', () => {
    fc.assert(
      fc.property(tiyn, tiyn, (a, b) => {
        const [held, cost] = a >= b ? [a, b] : [b, a];
        for (const es of [
          topup('u', a, 'kaspi'),
          hold('u', a),
          release('u', a),
          capture('u', held, cost),
          partnerShare('p', a),
          partnerPayout('p', a),
          refund('u', a),
        ]) {
          expect(sum(es)).toBe(0n);
          expect(() => assertBalanced(es)).not.toThrow();
        }
      }),
    );
  });

  it('partnerShare: revenue → partner_payable:{partnerId}', () => {
    expect(partnerShare('p1', 500n)).toEqual([
      { account: 'revenue', amount: -500n },
      { account: 'partner_payable:p1', amount: 500n },
    ]);
    expect(() => partnerShare('p1', 0n)).toThrow(UnbalancedPostingError);
  });

  it('partnerPayout: partner_payable → partner_payouts, the debt never goes below 0', () => {
    expect(partnerPayout('p1', 500n)).toEqual([
      { account: 'partner_payable:p1', amount: -500n },
      { account: 'partner_payouts', amount: 500n },
    ]);
    expect(() => partnerPayout('p1', 0n)).toThrow(UnbalancedPostingError);
    expect(nonNegative('partner_payable:p1')).toBe(true);
    expect(nonNegative('partner_payouts')).toBe(false);
  });

  it('refund: revenue → wallet, the mirror of charge', () => {
    expect(refund('u', 500n)).toEqual([
      { account: 'revenue', amount: -500n },
      { account: 'user_wallet:u', amount: 500n },
    ]);
    expect(() => refund('u', 0n)).toThrow(UnbalancedPostingError);
  });

  it('charge: wallet → revenue', () => {
    expect(charge('u', 500n)).toEqual([
      { account: 'user_wallet:u', amount: -500n },
      { account: 'revenue', amount: 500n },
    ]);
    expect(() => charge('u', 0n)).toThrow(UnbalancedPostingError);
  });

  it('hold: wallet → hold; release is its mirror', () => {
    expect(hold('u', 500n)).toEqual([
      { account: 'user_wallet:u', amount: -500n },
      { account: 'user_hold:u', amount: 500n },
    ]);
    expect(release('u', 500n)).toEqual([
      { account: 'user_wallet:u', amount: 500n },
      { account: 'user_hold:u', amount: -500n },
    ]);
  });

  it('capture: cost to revenue, rest back; zero legs dropped', () => {
    expect(capture('u', 1000n, 300n)).toEqual([
      { account: 'user_hold:u', amount: -1000n },
      { account: 'revenue', amount: 300n },
      { account: 'user_wallet:u', amount: 700n },
    ]);
    expect(capture('u', 1000n, 1000n)).toHaveLength(2);
    expect(capture('u', 1000n, 0n)).toHaveLength(2);
  });

  it('refuses non-positive amounts, cost above the hold, unbalanced or short postings', () => {
    expect(() => hold('u', 0n)).toThrow(UnbalancedPostingError);
    expect(() => topup('u', -1n, 'acquirer')).toThrow(UnbalancedPostingError);
    expect(() => capture('u', 100n, 101n)).toThrow(UnbalancedPostingError);
    expect(() => assertBalanced([{ account: 'a', amount: 1n }])).toThrow(UnbalancedPostingError);
    expect(() =>
      assertBalanced([
        { account: 'a', amount: 1n },
        { account: 'b', amount: -2n },
      ]),
    ).toThrow(UnbalancedPostingError);
  });
});
