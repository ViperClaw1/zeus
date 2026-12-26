import { createHash, randomInt, timingSafeEqual } from 'node:crypto';
import { HttpStatus, Inject, Injectable } from '@nestjs/common';
import type Redis from 'ioredis';
import { ProblemException } from '../common/problem';
import { ENV, Env } from '../config/env';
import { REDIS } from '../infra/infra.module';
import { otpText, type SmsLanguage } from './sms-templates';
import { SmsService } from './sms.service';

/** Limits from docs/specs/auth.md and architecture.md §8. */
export const OTP = {
  ttlSec: 180,
  resendSec: 60,
  perHour: 5,
  maxAttempts: 5,
  lockSec: 15 * 60,
  testCode: '000000',
} as const;

const key = {
  code: (p: string) => `otp:code:${p}`,
  attempts: (p: string) => `otp:attempts:${p}`,
  lock: (p: string) => `otp:lock:${p}`,
  resend: (p: string) => `otp:resend:${p}`,
  hourly: (p: string) => `otp:hourly:${p}`,
};

// ponytail: plain sha256 of a 6-digit code; Redis is private and the code
// lives 3 min with 5 attempts. Add an HMAC key if Redis ever gets exposed.
const hash = (phone: string, code: string) => createHash('sha256').update(`${phone}:${code}`).digest();

@Injectable()
export class OtpService {
  constructor(
    @Inject(REDIS) private readonly redis: Redis,
    @Inject(ENV) private readonly env: Env,
    private readonly sms: SmsService,
  ) {}

  async send(phone: string, language: SmsLanguage = 'ru'): Promise<void> {
    if (phone === this.env.otpReviewPhone) {
      // Store review: the code is public (000000), so limits protect nothing and would only lock the reviewer out.
      await this.redis.set(key.code(phone), hash(phone, OTP.testCode), 'EX', OTP.ttlSec);
      return;
    }
    await this.assertNotLocked(phone);

    if (!(await this.redis.set(key.resend(phone), '1', 'EX', OTP.resendSec, 'NX'))) {
      throw tooMany('otp_resend_too_early', await this.redis.ttl(key.resend(phone)));
    }
    const sent = await this.redis.incr(key.hourly(phone));
    if (sent === 1) await this.redis.expire(key.hourly(phone), 3600);
    if (sent > OTP.perHour) throw tooMany('otp_hourly_limit', await this.redis.ttl(key.hourly(phone)));

    const code = this.env.otpTestMode ? OTP.testCode : String(randomInt(0, 1_000_000)).padStart(6, '0');
    await this.redis.multi().set(key.code(phone), hash(phone, code), 'EX', OTP.ttlSec).del(key.attempts(phone)).exec();
    await this.sms.send(phone, otpText(language, code), OTP.ttlSec);
  }

  /** Throws `otp_expired` / `otp_invalid` / `otp_locked`; on success the code is spent. */
  async verify(phone: string, code: string): Promise<void> {
    await this.assertNotLocked(phone);

    const stored = await this.redis.getBuffer(key.code(phone));
    if (!stored) throw new ProblemException(HttpStatus.UNAUTHORIZED, 'otp_expired');

    if (!timingSafeEqual(stored, hash(phone, code))) {
      if (phone === this.env.otpReviewPhone) throw new ProblemException(HttpStatus.UNAUTHORIZED, 'otp_invalid');
      const attempts = await this.redis.incr(key.attempts(phone));
      await this.redis.expire(key.attempts(phone), OTP.lockSec);
      if (attempts >= OTP.maxAttempts) {
        await this.redis
          .multi()
          .set(key.lock(phone), '1', 'EX', OTP.lockSec)
          .del(key.code(phone), key.attempts(phone))
          .exec();
        throw tooMany('otp_locked', OTP.lockSec);
      }
      throw new ProblemException(HttpStatus.UNAUTHORIZED, 'otp_invalid');
    }
    await this.redis.del(key.code(phone), key.attempts(phone));
  }

  private async assertNotLocked(phone: string): Promise<void> {
    const ttl = await this.redis.ttl(key.lock(phone));
    if (ttl > 0) throw tooMany('otp_locked', ttl);
  }
}

const tooMany = (code: string, retryAfterSec: number) =>
  new ProblemException(HttpStatus.TOO_MANY_REQUESTS, code, Math.max(retryAfterSec, 1));
