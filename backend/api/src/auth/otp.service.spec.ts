import type Redis from 'ioredis';
import type { Env } from '../config/env';
import { ProblemException } from '../common/problem';
import { OTP, OtpService } from './otp.service';
import type { SmsService } from './sms.service';

/** Just the ioredis calls OtpService makes; TTLs follow Date.now (fake timers). */
class FakeRedis {
  private readonly store = new Map<string, { value: string | Buffer; expiresAt: number | undefined }>();

  private live(key: string) {
    const entry = this.store.get(key);
    if (entry?.expiresAt !== undefined && entry.expiresAt <= Date.now()) this.store.delete(key);
    return this.store.get(key);
  }

  async set(key: string, value: string | Buffer, _ex: 'EX', sec: number, nx?: 'NX') {
    if (nx && this.live(key)) return null;
    this.store.set(key, { value, expiresAt: Date.now() + sec * 1000 });
    return 'OK';
  }

  async ttl(key: string) {
    const entry = this.live(key);
    if (!entry) return -2;
    return entry.expiresAt === undefined ? -1 : Math.ceil((entry.expiresAt - Date.now()) / 1000);
  }

  async incr(key: string) {
    const entry = this.live(key);
    const next = Number(entry?.value ?? 0) + 1;
    this.store.set(key, { value: String(next), expiresAt: entry?.expiresAt });
    return next;
  }

  async expire(key: string, sec: number) {
    const entry = this.live(key);
    if (entry) entry.expiresAt = Date.now() + sec * 1000;
    return entry ? 1 : 0;
  }

  async getBuffer(key: string) {
    const value = this.live(key)?.value;
    return value === undefined ? null : Buffer.from(value);
  }

  async del(...keys: string[]) {
    return keys.filter((k) => this.store.delete(k)).length;
  }

  multi() {
    const ops: Array<() => Promise<unknown>> = [];
    const chain = {
      set: (...args: Parameters<FakeRedis['set']>) => (ops.push(() => this.set(...args)), chain),
      del: (...keys: string[]) => (ops.push(() => this.del(...keys)), chain),
      exec: async () => {
        for (const op of ops) await op();
        return [];
      },
    };
    return chain;
  }
}

const PHONE = '+77001110000';
const REVIEW = '+77009990000';

async function codeOf(promise: Promise<unknown>): Promise<string> {
  const error: unknown = await promise.then(
    () => undefined,
    (e: unknown) => e,
  );
  if (!(error instanceof ProblemException)) throw new Error(`expected ProblemException, got ${String(error)}`);
  return error.code;
}

describe('OtpService', () => {
  let otp: OtpService;
  let sms: { send: jest.Mock };

  beforeEach(() => {
    jest.useFakeTimers();
    sms = { send: jest.fn().mockResolvedValue(undefined) };
    const env = { otpTestMode: true } as Env;
    otp = new OtpService(new FakeRedis() as unknown as Redis, env, sms as unknown as SmsService);
  });

  afterEach(() => jest.useRealTimers());

  const resendLater = () => jest.advanceTimersByTime(OTP.resendSec * 1000);

  it('sends the test code and accepts it once', async () => {
    await otp.send(PHONE);
    expect(sms.send).toHaveBeenCalledWith(PHONE, `ZEUS: код входа ${OTP.testCode}`, OTP.ttlSec);

    await expect(otp.verify(PHONE, OTP.testCode)).resolves.toBeUndefined();
    expect(await codeOf(otp.verify(PHONE, OTP.testCode))).toBe('otp_expired');
  });

  it('Kazakh text when the app asks for it', async () => {
    await otp.send(PHONE, 'kk');
    expect(sms.send).toHaveBeenCalledWith(PHONE, `ZEUS: кіру коды ${OTP.testCode}`, OTP.ttlSec);
  });

  it('code expires after 3 minutes', async () => {
    await otp.send(PHONE);
    jest.advanceTimersByTime(OTP.ttlSec * 1000);
    expect(await codeOf(otp.verify(PHONE, OTP.testCode))).toBe('otp_expired');
  });

  it('resend is allowed only after 60 s', async () => {
    await otp.send(PHONE);
    expect(await codeOf(otp.send(PHONE))).toBe('otp_resend_too_early');
    resendLater();
    await expect(otp.send(PHONE)).resolves.toBeUndefined();
  });

  it('at most 5 SMS per hour, counter resets after an hour', async () => {
    for (let i = 0; i < OTP.perHour; i++) {
      await otp.send(PHONE);
      resendLater();
    }
    expect(await codeOf(otp.send(PHONE))).toBe('otp_hourly_limit');
    expect(sms.send).toHaveBeenCalledTimes(OTP.perHour);

    jest.advanceTimersByTime(3600 * 1000);
    await expect(otp.send(PHONE)).resolves.toBeUndefined();
  });

  it('5 wrong codes lock the phone for 15 minutes, even with the right code', async () => {
    await otp.send(PHONE);
    for (let i = 1; i < OTP.maxAttempts; i++) {
      expect(await codeOf(otp.verify(PHONE, '111111'))).toBe('otp_invalid');
    }
    const error = await otp.verify(PHONE, '111111').catch((e: ProblemException) => e);
    expect(error).toMatchObject({ code: 'otp_locked', retryAfterSec: OTP.lockSec });

    expect(await codeOf(otp.verify(PHONE, OTP.testCode))).toBe('otp_locked');
    resendLater();
    expect(await codeOf(otp.send(PHONE))).toBe('otp_locked');

    jest.advanceTimersByTime(OTP.lockSec * 1000);
    await otp.send(PHONE);
    await expect(otp.verify(PHONE, OTP.testCode)).resolves.toBeUndefined();
  });

  it('review number: 000000 without SMS, limits or lock, even outside test mode', async () => {
    const env = { otpTestMode: false, otpReviewPhone: REVIEW } as Env;
    const review = new OtpService(new FakeRedis() as unknown as Redis, env, sms as unknown as SmsService);
    for (let i = 0; i < OTP.perHour + 2; i++) await review.send(REVIEW); // no resend pause, no hourly cap
    expect(sms.send).not.toHaveBeenCalled();
    for (let i = 0; i < OTP.maxAttempts + 2; i++)
      expect(await codeOf(review.verify(REVIEW, '111111'))).toBe('otp_invalid');
    await expect(review.verify(REVIEW, OTP.testCode)).resolves.toBeUndefined();
    // Any other number still gets a random code by SMS.
    await review.send(PHONE);
    expect(sms.send).toHaveBeenCalledWith(PHONE, expect.not.stringContaining(OTP.testCode), OTP.ttlSec);
  });

  it('a new code resets the wrong-attempt counter', async () => {
    await otp.send(PHONE);
    for (let i = 1; i < OTP.maxAttempts; i++) await codeOf(otp.verify(PHONE, '111111'));
    resendLater();
    await otp.send(PHONE);
    expect(await codeOf(otp.verify(PHONE, '111111'))).toBe('otp_invalid');
  });
});
