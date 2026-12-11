import { Controller, Get, Query } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { type Wallet, type WalletTransaction, WalletService } from './wallet.service';

/** Spec wallet-payments. Own wallet only: the id comes from the JWT, never from the request. */
@Controller('wallet')
@Roles('client')
export class WalletController {
  constructor(private readonly wallet: WalletService) {}

  @Get()
  get(@CurrentUser() user: AuthUser): Promise<Wallet> {
    return this.wallet.wallet(user.id);
  }

  @Get('transactions')
  history(
    @CurrentUser() user: AuthUser,
    @Query('cursor') cursor?: string,
  ): Promise<{ items: WalletTransaction[]; nextCursor: string | null }> {
    return this.wallet.history(user.id, cursor);
  }
}
