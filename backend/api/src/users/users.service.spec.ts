import { UnauthorizedException } from '@nestjs/common';
import { ProblemException } from '../common/problem';
import type { AdminUsersService } from '../admin/admin-users.service';
import type { UsersRepository } from './users.repository';
import { UsersService } from './users.service';

describe('UsersService.getMe', () => {
  const me = { id: 'U1', phone: '+77001234567', role: 'client' };
  const service = (row: typeof me | null) =>
    new UsersService(
      { findById: jest.fn().mockResolvedValue(row) } as unknown as UsersRepository,
      {} as AdminUsersService,
    );

  it('returns phone and role of the token owner', async () => {
    await expect(service(me).getMe('U1')).resolves.toEqual(me);
  });

  it('a deleted account with a still valid token → 401', async () => {
    await expect(service(null).getMe('U1')).rejects.toBeInstanceOf(UnauthorizedException);
  });
});

describe('UsersService.deleteMe', () => {
  const service = (money: boolean) => {
    const repo = { delete: jest.fn().mockResolvedValue(undefined) };
    const accounts = { hasMoney: jest.fn().mockResolvedValue(money) };
    return {
      repo,
      users: new UsersService(repo as unknown as UsersRepository, accounts as unknown as AdminUsersService),
    };
  };

  it('money on the wallet or in a hold → 409 balance_not_zero, nothing deleted', async () => {
    const { repo, users } = service(true);
    const err = await users.deleteMe('U1').catch((e: ProblemException) => e);
    expect(err).toMatchObject({ code: 'balance_not_zero' });
    expect(repo.delete).not.toHaveBeenCalled();
  });

  it('empty wallet → deleted', async () => {
    const { repo, users } = service(false);
    await users.deleteMe('U1');
    expect(repo.delete).toHaveBeenCalledWith('U1');
  });
});
