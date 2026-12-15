import { Module } from '@nestjs/common';
import { LedgerModule } from '../ledger/ledger.module';
import { AdminStationMonthsController, PartnerAccrualsController } from './partner-accruals.controller';
import { PartnerAccrualsRepository } from './partner-accruals.repository';
import { PartnerAccrualsService } from './partner-accruals.service';

/** Partner money: opex, month close, accruals (spec partner-mode). */
@Module({
  imports: [LedgerModule],
  controllers: [AdminStationMonthsController, PartnerAccrualsController],
  providers: [PartnerAccrualsService, PartnerAccrualsRepository],
})
export class PartnersModule {}
