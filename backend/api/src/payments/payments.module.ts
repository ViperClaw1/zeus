import { Module } from '@nestjs/common';
import { ENV, type Env } from '../config/env';
import { LedgerModule } from '../ledger/ledger.module';
import { AcquirerProvider, FakeAcquirer } from './providers/acquirer.provider';
import { TopupsController } from './topups.controller';
import { TopupsRepository } from './topups.repository';
import { TopupsService } from './topups.service';

/** Spec wallet-payments: card top-ups (ADR-0018). Kaspi check/pay comes next in this module. */
@Module({
  imports: [LedgerModule],
  controllers: [TopupsController],
  providers: [
    TopupsService,
    TopupsRepository,
    {
      provide: AcquirerProvider,
      inject: [ENV],
      useFactory: (env: Env): AcquirerProvider | null => (env.acquirer === 'fake' ? new FakeAcquirer() : null),
    },
  ],
})
export class PaymentsModule {}
