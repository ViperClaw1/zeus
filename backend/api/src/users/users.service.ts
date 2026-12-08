import { Injectable } from '@nestjs/common';
import { UsersRepository } from './users.repository';

@Injectable()
export class UsersService {
  constructor(private readonly repo: UsersRepository) {}

  /**
   * App Store requirement. Hard delete: tokens go by cascade.
   * TODO(Н6, ledger): 409 `balance_not_zero` when the wallet is not empty;
   * once sessions/ledger reference users, anonymize instead of delete.
   */
  async deleteMe(userId: string): Promise<void> {
    await this.repo.delete(userId);
  }
}
