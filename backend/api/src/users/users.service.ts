import { Injectable, UnauthorizedException } from '@nestjs/common';
import { UsersRepository } from './users.repository';

export interface MeView {
  id: string;
  phone: string;
  role: string;
}

@Injectable()
export class UsersService {
  constructor(private readonly repo: UsersRepository) {}

  /** Profile header. A valid token for a deleted user → 401: sign in again. */
  async getMe(userId: string): Promise<MeView> {
    const me = await this.repo.findById(userId);
    if (!me) throw new UnauthorizedException();
    return me;
  }

  /**
   * App Store requirement. Hard delete: tokens go by cascade, charging
   * sessions stay with `user_id = NULL` (station history).
   * TODO(Н6, ledger): 409 `balance_not_zero` when the wallet is not empty;
   * once the ledger references users, anonymize instead of delete.
   */
  async deleteMe(userId: string): Promise<void> {
    await this.repo.delete(userId);
  }
}
