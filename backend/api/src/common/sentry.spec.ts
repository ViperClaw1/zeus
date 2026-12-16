import type { ErrorEvent } from '@sentry/node';
import { mask, scrub, throttle } from './sentry';

describe('sentry scrubbing (CLAUDE.md rule 5: nothing personal leaves Kazakhstan)', () => {
  it('masks phones, emails, tokens, accounts and tax ids; keeps ids, dates and amounts', () => {
    expect(mask('otp for +77005550001 and 996312908070 failed')).toBe('otp for [phone] and [phone] failed');
    expect(mask('mail partner@energyplus.kg')).toBe('mail [email]');
    expect(mask('Authorization: Bearer abc.def')).toBe('Authorization: Bearer [token]');
    expect(mask('t=eyJhbGciOi.eyJzdWIiOiIx.c2lnbmF0dXJl')).toBe('t=[jwt]');
    expect(mask('iban KG21OPTI0000000000004417, bin 250720241001 inn 02507202410018')).toBe(
      'iban [account], bin [tax-id] inn [tax-id]',
    );
    const safe =
      'station 3f1e2d4c-0000-4000-8000-123456789012 at 2026-12-16T10:00:00Z, 1700000000000 ms, 60000000 tiyn';
    expect(mask(safe)).toBe(safe);
  });

  it('request: method and path only; user: id only; every string masked', () => {
    const event = {
      message: 'failed for +77005550001',
      request: {
        method: 'POST',
        url: 'https://zeus.kz/api/v1/auth/otp?phone=%2B77005550001',
        data: { phone: '+77005550001' },
        headers: { authorization: 'Bearer x' },
        cookies: { zeus_rt: 'secret' },
      },
      user: { id: 'u1', ip_address: '10.0.0.1', email: 'a@b.kz' },
      extra: { nested: ['call +77005550001'] },
    } as unknown as ErrorEvent;
    expect(scrub(event)).toEqual({
      message: 'failed for [phone]',
      request: { method: 'POST', url: 'https://zeus.kz/api/v1/auth/otp' },
      user: { id: 'u1' },
      extra: { nested: ['call [phone]'] },
    });
  });

  it('throttle: the same error once per window, other errors pass', () => {
    let t = 0;
    const repeat = throttle(1000, () => t);
    const err = (value: string) => ({ exception: { values: [{ type: 'Error', value }] } }) as ErrorEvent;
    expect(repeat(err('redis down'))).toBe(false);
    expect(repeat(err('redis down'))).toBe(true);
    expect(repeat(err('other'))).toBe(false);
    t = 1000;
    expect(repeat(err('redis down'))).toBe(false);
  });
});
