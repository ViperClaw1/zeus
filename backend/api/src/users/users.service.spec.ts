import { UnauthorizedException } from '@nestjs/common';
import type { UsersRepository } from './users.repository';
import { UsersService } from './users.service';

describe('UsersService.getMe', () => {
  const me = { id: 'U1', phone: '+77001234567', role: 'client' };
  const service = (row: typeof me | null) =>
    new UsersService({ findById: jest.fn().mockResolvedValue(row) } as unknown as UsersRepository);

  it('returns phone and role of the token owner', async () => {
    await expect(service(me).getMe('U1')).resolves.toEqual(me);
  });

  it('a deleted account with a still valid token → 401', async () => {
    await expect(service(null).getMe('U1')).rejects.toBeInstanceOf(UnauthorizedException);
  });
});
