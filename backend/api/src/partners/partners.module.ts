import { Module } from '@nestjs/common';
import { LedgerModule } from '../ledger/ledger.module';
import { AdminStationMonthsController, PartnerAccrualsController } from './partner-accruals.controller';
import { PartnerAccrualsRepository } from './partner-accruals.repository';
import { PartnerAccrualsService } from './partner-accruals.service';
import { AdminPartnerPayoutsController, PartnerPayoutsController } from './partner-payouts.controller';
import { PartnerPayoutsRepository } from './partner-payouts.repository';
import { PartnerPayoutsService } from './partner-payouts.service';

/** Partner money: opex, month close, accruals, payouts (spec partner-mode). */
@Module({
  imports: [LedgerModule],
  controllers: [
    AdminStationMonthsController,
    PartnerAccrualsController,
    AdminPartnerPayoutsController,
    PartnerPayoutsController,
  ],
  providers: [PartnerAccrualsService, PartnerAccrualsRepository, PartnerPayoutsService, PartnerPayoutsRepository],
})
export class PartnersModule {}
