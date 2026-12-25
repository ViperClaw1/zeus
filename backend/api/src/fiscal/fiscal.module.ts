import { Module } from '@nestjs/common';
import { ENV, type Env } from '../config/env';
import { FiscalRepository } from './fiscal.repository';
import { FiscalService } from './fiscal.service';
import { FakeFiscal, FiscalProvider } from './providers/fiscal.provider';
import { TestReceiptController } from './test-receipt.controller';

/** Spec wallet-payments «Фискальный чек» (ADR-0019). */
@Module({
  controllers: [TestReceiptController],
  providers: [
    FiscalRepository,
    FiscalService,
    {
      provide: FiscalProvider,
      inject: [ENV],
      useFactory: (env: Env): FiscalProvider | null =>
        env.fiscal === 'fake' ? new FakeFiscal(env.publicApiUrl) : null,
    },
  ],
})
export class FiscalModule {}
