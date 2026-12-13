import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { HttpStatus, Injectable } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Role, User } from '@prisma/client';
import { ProblemException } from '../common/problem';
import { AuthRepository } from './auth.repository';
import { OtpService } from './otp.service';

/** Token lifetimes are fixed by the spec, not configurable. */
export const ACCESS_TTL_SEC = 15 * 60;
export const REFRESH_TTL_MS = 30 * 24 * 3600 * 1000;

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
  role: Role;
}

const sha256 = (s: string) => createHash('sha256').update(s).digest('hex');

@Injectable()
export class AuthService {
  constructor(
    private readonly repo: AuthRepository,
    private readonly otp: OtpService,
    private readonly jwt: JwtService,
  ) {}

  requestOtp(phone: string): Promise<void> {
    return this.otp.send(phone);
  }

  /** The code is not sent to numbers without a partner account (spec auth). */
  async requestPartnerOtp(phone: string): Promise<void> {
    if (!(await this.repo.findUser(phone, Role.partner))) {
      throw new ProblemException(HttpStatus.NOT_FOUND, 'partner_not_found');
    }
    await this.otp.send(phone);
  }

  async verify(phone: string, code: string, mode: Role): Promise<AuthTokens> {
    await this.otp.verify(phone, code);
    const user = mode === Role.client ? await this.repo.upsertClient(phone) : await this.repo.findUser(phone, mode);
    if (!user) throw new ProblemException(HttpStatus.FORBIDDEN, 'role_mismatch');
    return this.issue(user, randomUUID());
  }

  /** Rotation; a revoked token used again revokes its whole family. */
  async refresh(refreshToken: string): Promise<AuthTokens> {
    const row = await this.repo.findRefreshToken(sha256(refreshToken));
    if (!row || row.expiresAt < new Date()) throw refreshInvalid();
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
