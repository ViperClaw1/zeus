import { HttpStatus, Injectable, UnauthorizedException } from '@nestjs/common';
import { ProblemException } from '../common/problem';
import { AdminUsersService } from '../admin/admin-users.service';
import { UsersRepository } from './users.repository';

export interface MeView {
  id: string;
  phone: string;
  role: string;
}

@Injectable()
export class UsersService {
  constructor(
    private readonly repo: UsersRepository,
    private readonly accounts: AdminUsersService,
  ) {}

  /** Profile header. A valid token for a deleted user → 401: sign in again. */
  async getMe(userId: string): Promise<MeView> {
    const me = await this.repo.findById(userId);
    if (!me) throw new UnauthorizedException();
    return me;
  }

  /**
   * App Store requirement. Hard delete: tokens go by cascade, charging
   * sessions stay with `user_id = NULL` (station history). Money on the wallet or
   * in a hold → 409 `balance_not_zero`: support refunds it first.
   */
  async deleteMe(userId: string): Promise<void> {
    if (await this.accounts.hasMoney(userId)) throw new ProblemException(HttpStatus.CONFLICT, 'balance_not_zero');
    await this.repo.delete(userId);
  }
}
