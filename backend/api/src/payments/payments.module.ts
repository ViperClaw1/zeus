import { Module } from '@nestjs/common';
import { ENV, type Env } from '../config/env';
import { LedgerModule } from '../ledger/ledger.module';
import { AcquirerProvider, FakeAcquirer } from './providers/acquirer.provider';
import { RefundsController } from './refunds.controller';
import { RefundsRepository } from './refunds.repository';
import { RefundsService } from './refunds.service';
import { TopupsController } from './topups.controller';
import { TopupsRepository } from './topups.repository';
import { TopupsService } from './topups.service';

/** Spec wallet-payments: card top-ups (ADR-0018) and manual refunds. Kaspi check/pay comes next in this module. */
@Module({
  imports: [LedgerModule],
  controllers: [TopupsController, RefundsController],
  providers: [
    TopupsService,
    TopupsRepository,
    RefundsService,
    RefundsRepository,
    {
      provide: AcquirerProvider,
      inject: [ENV],
      useFactory: (env: Env): AcquirerProvider | null => (env.acquirer === 'fake' ? new FakeAcquirer() : null),
    },
  ],
  exports: [RefundsService],
})
export class PaymentsModule {}
