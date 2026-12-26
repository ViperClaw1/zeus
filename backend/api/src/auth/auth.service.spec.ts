import { createHash } from 'node:crypto';
import type { JwtService } from '@nestjs/jwt';
import { Role, type User } from '@prisma/client';
import { ProblemException } from '../common/problem';
import type { Env } from '../config/env';
import type { AuthRepository } from './auth.repository';
import { AuthService } from './auth.service';
import type { OtpService } from './otp.service';

const PHONE = '+77001110000';
const REVIEW = '+77009990000';
const sha256 = (s: string) => createHash('sha256').update(s).digest('hex');
const user = (role: Role, blockedAt: Date | null = null): User => ({
  id: `id-${role}`,
  phone: PHONE,
  role,
  name: null,
  createdAt: new Date(),
  blockedAt,
});

describe('AuthService', () => {
  let repo: Record<keyof AuthRepository, jest.Mock>;
  let otp: { send: jest.Mock; verify: jest.Mock };
  let jwt: { signAsync: jest.Mock };
  let auth: AuthService;

  beforeEach(() => {
    repo = {
      findUser: jest.fn().mockResolvedValue(null),
      upsertClient: jest.fn().mockResolvedValue(user(Role.client)),
      createRefreshToken: jest.fn().mockResolvedValue({}),
      findRefreshToken: jest.fn().mockResolvedValue(null),
      revokeRefreshToken: jest.fn().mockResolvedValue(true),
      revokeFamily: jest.fn().mockResolvedValue({ count: 2 }),
      revokeByHash: jest.fn().mockResolvedValue({ count: 1 }),
    };
    otp = { send: jest.fn().mockResolvedValue(undefined), verify: jest.fn().mockResolvedValue(undefined) };
    jwt = { signAsync: jest.fn().mockResolvedValue('access') };
    auth = new AuthService(
      repo as unknown as AuthRepository,
      otp as unknown as OtpService,
      jwt as unknown as JwtService,
      { otpReviewPhone: REVIEW } as Env,
    );
  });

  it('review number: client only — never the admin panel, never a partner account', async () => {
    expect(await problemCode(auth.verify(REVIEW, '000000', Role.admin))).toBe('role_mismatch');
    expect(otp.verify).not.toHaveBeenCalled();
    repo.findUser.mockResolvedValue({ ...user(Role.partner), phone: REVIEW });
    expect(await problemCode(auth.verify(REVIEW, '000000', Role.client))).toBe('role_mismatch');
    repo.findUser.mockResolvedValue(null);
    expect((await auth.verify(REVIEW, '000000', Role.client)).role).toBe(Role.client);
  });

  const problemCode = (p: Promise<unknown>) => p.catch((e: ProblemException) => e.code);

  it('mobile verify: a number bound to a partner logs in as the partner, no client account', async () => {
    repo.findUser.mockResolvedValue(user(Role.partner));
    const tokens = await auth.verify(PHONE, '000000', Role.client);

    expect(repo.findUser).toHaveBeenCalledWith(PHONE, Role.partner);
    expect(repo.upsertClient).not.toHaveBeenCalled();
    expect(tokens.role).toBe(Role.partner);
  });

  it('admin verify for a number without the admin role → role_mismatch', async () => {
    expect(await problemCode(auth.verify(PHONE, '000000', Role.admin))).toBe('role_mismatch');
    expect(repo.findUser).toHaveBeenCalledWith(PHONE, Role.admin);
  });

  it('admin verify: an admin first, else an accountant', async () => {
    repo.findUser.mockImplementation(async (_: string, role: Role) => (role === Role.accountant ? user(role) : null));
    expect((await auth.verify(PHONE, '000000', Role.admin)).role).toBe(Role.accountant);
    repo.findUser.mockImplementation(async (_: string, role: Role) => user(role));
    expect((await auth.verify(PHONE, '000000', Role.admin)).role).toBe(Role.admin);
  });

  it('a blocked account never logs in and its refresh tokens do not work', async () => {
    repo.upsertClient.mockResolvedValue(user(Role.client, new Date()));
    expect(await problemCode(auth.verify(PHONE, '000000', Role.client))).toBe('account_blocked');
    expect(jwt.signAsync).not.toHaveBeenCalled();
    repo.findRefreshToken.mockResolvedValue({
      id: 't',
      familyId: 'f',
      expiresAt: new Date(Date.now() + 60_000),
      user: user(Role.client, new Date()),
    });
    expect(await problemCode(auth.refresh('rt'))).toBe('refresh_invalid');
  });

  it('client verify creates the account and issues tokens; only the hash is stored', async () => {
    const tokens = await auth.verify(PHONE, '000000', Role.client);

    expect(repo.upsertClient).toHaveBeenCalledWith(PHONE);
    expect(jwt.signAsync).toHaveBeenCalledWith({ sub: 'id-client', role: Role.client });
    expect(tokens).toMatchObject({ accessToken: 'access', role: Role.client });

    const stored = repo.createRefreshToken.mock.calls[0][0] as { tokenHash: string; expiresAt: Date };
    expect(stored.tokenHash).toBe(sha256(tokens.refreshToken));
    const days = (stored.expiresAt.getTime() - Date.now()) / 86_400_000;
    expect(days).toBeCloseTo(30, 0);
  });

  it('partner/admin verify without that account → 403 role_mismatch, nothing created', async () => {
    expect(await problemCode(auth.verify(PHONE, '000000', Role.admin))).toBe('role_mismatch');
    expect(repo.findUser).toHaveBeenCalledWith(PHONE, Role.admin);
    expect(repo.upsertClient).not.toHaveBeenCalled();
    expect(repo.createRefreshToken).not.toHaveBeenCalled();
  });

  it('a wrong code issues no tokens', async () => {
    otp.verify.mockRejectedValue(new ProblemException(401, 'otp_invalid'));
    expect(await problemCode(auth.verify(PHONE, '111111', Role.client))).toBe('otp_invalid');
    expect(repo.createRefreshToken).not.toHaveBeenCalled();
  });

  describe('refresh', () => {
    const row = (over: object = {}) => ({
      id: 'rt1',
      familyId: 'fam',
      expiresAt: new Date(Date.now() + 60_000),
      user: user(Role.client),
      ...over,
    });

    it('rotates within the same family', async () => {
      repo.findRefreshToken.mockResolvedValue(row());
      await auth.refresh('old');

      expect(repo.findRefreshToken).toHaveBeenCalledWith(sha256('old'));
      expect(repo.revokeRefreshToken).toHaveBeenCalledWith('rt1');
      expect(repo.createRefreshToken).toHaveBeenCalledWith(expect.objectContaining({ familyId: 'fam' }));
    });

    it('unknown or expired token → 401 refresh_invalid', async () => {
      expect(await problemCode(auth.refresh('nope'))).toBe('refresh_invalid');
      repo.findRefreshToken.mockResolvedValue(row({ expiresAt: new Date(Date.now() - 1) }));
      expect(await problemCode(auth.refresh('old'))).toBe('refresh_invalid');
      expect(repo.createRefreshToken).not.toHaveBeenCalled();
    });

    it('reuse of a revoked token revokes the whole family', async () => {
      repo.findRefreshToken.mockResolvedValue(row());
      repo.revokeRefreshToken.mockResolvedValue(false);

      expect(await problemCode(auth.refresh('old'))).toBe('refresh_invalid');
      expect(repo.revokeFamily).toHaveBeenCalledWith('fam');
      expect(repo.createRefreshToken).not.toHaveBeenCalled();
    });
  });

  it('logout revokes by hash', async () => {
    await auth.logout('rt');
    expect(repo.revokeByHash).toHaveBeenCalledWith(sha256('rt'));
  });
});
