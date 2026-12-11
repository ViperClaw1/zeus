import { Module } from '@nestjs/common';
import { WalletController } from './wallet.controller';
import { WalletRepository } from './wallet.repository';
import { WalletService } from './wallet.service';

/** Spec wallet-payments: balance and history (top-ups and refunds come with payments, Н7). */
@Module({ controllers: [WalletController], providers: [WalletService, WalletRepository] })
export class WalletModule {}
