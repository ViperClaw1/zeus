import { Module } from '@nestjs/common';
import { LedgerModule } from '../ledger/ledger.module';
import { AdminStationMonthsController, PartnerAccrualsController } from './partner-accruals.controller';
import { PartnerAccrualsRepository } from './partner-accruals.repository';
import { PartnerAccrualsService } from './partner-accruals.service';
import { PartnerDashboardController } from './partner-dashboard.controller';
import { PartnerDashboardRepository } from './partner-dashboard.repository';
import { PartnerDashboardService } from './partner-dashboard.service';
import { AdminPartnerPayoutsController, PartnerPayoutsController } from './partner-payouts.controller';
import { PartnerPayoutsRepository } from './partner-payouts.repository';
import { PartnerPayoutsService } from './partner-payouts.service';
import { PartnerReportController } from './partner-report.controller';
import { PartnerReportRepository } from './partner-report.repository';
import { PartnerReportService } from './partner-report.service';

/** Partner money: opex, month close, accruals, payouts, home and Excel report (spec partner-mode). */
@Module({
  imports: [LedgerModule],
  controllers: [
    AdminStationMonthsController,
    PartnerAccrualsController,
    AdminPartnerPayoutsController,
    PartnerPayoutsController,
    PartnerDashboardController,
    PartnerReportController,
  ],
  providers: [
    PartnerAccrualsService,
    PartnerAccrualsRepository,
    PartnerPayoutsService,
    PartnerPayoutsRepository,
    PartnerDashboardService,
    PartnerDashboardRepository,
    PartnerReportService,
    PartnerReportRepository,
  ],
})
export class PartnersModule {}
