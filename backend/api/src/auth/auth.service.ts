import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { HttpStatus, Inject, Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Role, User } from '@prisma/client';
import { ProblemException } from '../common/problem';
import { ENV, Env } from '../config/env';
import { AuthRepository } from './auth.repository';
import { OtpService } from './otp.service';
import type { SmsLanguage } from './sms-templates';

/** Token lifetimes are fixed by the spec, not configurable. */
export const ACCESS_TTL_SEC = 15 * 60;
export const REFRESH_TTL_MS = 30 * 24 * 3600 * 1000;

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
  role: Role;
}

/** Login modes of `POST /auth/verify`: the mobile app or the admin panel. */
export type AuthMode = typeof Role.client | typeof Role.admin;
export const AUTH_MODES: AuthMode[] = [Role.client, Role.admin];

/** `+7` (KZ) + 10 digits or `+996` (KG) + 9 digits — the `Phone` schema. */
export const PHONE_PATTERN = /^(\+7\d{10}|\+996\d{9})$/;

const sha256 = (s: string) => createHash('sha256').update(s).digest('hex');

@Injectable()
export class AuthService {
  constructor(
    private readonly repo: AuthRepository,
    private readonly otp: OtpService,
    private readonly jwt: JwtService,
    @Inject(ENV) private readonly env: Env,
  ) {}

  requestOtp(phone: string, language: SmsLanguage): Promise<void> {
    return this.otp.send(phone, language);
  }

  /**
   * `client` mode (the mobile app): the role comes from the account — a number the admin bound to a partner
   * logs in as the partner, any other number as a client (created on first login). `admin`: the admin panel,
   * as an admin or else an accountant. A blocked account never logs in.
   */
  async verify(phone: string, code: string, mode: AuthMode): Promise<AuthTokens> {
    // The review number's code is public: it may never open the admin panel or a partner account.
    if (phone === this.env.otpReviewPhone && mode !== Role.client)
      throw new ProblemException(HttpStatus.FORBIDDEN, 'role_mismatch');
    await this.otp.verify(phone, code);
    const user =
      mode === Role.admin
        ? ((await this.repo.findUser(phone, Role.admin)) ?? (await this.repo.findUser(phone, Role.accountant)))
        : ((await this.repo.findUser(phone, Role.partner)) ?? (await this.repo.upsertClient(phone)));
    if (!user || (phone === this.env.otpReviewPhone && user.role !== Role.client))
      throw new ProblemException(HttpStatus.FORBIDDEN, 'role_mismatch');
    if (user.blockedAt) throw new ProblemException(HttpStatus.FORBIDDEN, 'account_blocked');
    return this.issue(user, randomUUID());
  }

  /** Rotation; a revoked token used again revokes its whole family. */
  async refresh(refreshToken: string): Promise<AuthTokens> {
    const row = await this.repo.findRefreshToken(sha256(refreshToken));
    // Blocking revokes the tokens; the check covers a token issued in the same instant.
    if (!row || row.expiresAt < new Date() || row.user.blockedAt) throw refreshInvalid();
    if (!(await this.repo.revokeRefreshToken(row.id))) {
      await this.repo.revokeFamily(row.familyId);
      throw refreshInvalid();
    }
    return this.issue(row.user, row.familyId);
  }

  async logout(refreshToken: string): Promise<void> {
    await this.repo.revokeByHash(sha256(refreshToken));
  }

  private async issue(user: User, familyId: string): Promise<AuthTokens> {
    const refreshToken = randomBytes(32).toString('base64url');
    await this.repo.createRefreshToken({
      userId: user.id,
      tokenHash: sha256(refreshToken),
      familyId,
      expiresAt: new Date(Date.now() + REFRESH_TTL_MS),
    });
    const accessToken = await this.jwt.signAsync({ sub: user.id, role: user.role });
    return { accessToken, refreshToken, role: user.role };
  }
}

const refreshInvalid = () => new ProblemException(HttpStatus.UNAUTHORIZED, 'refresh_invalid');
