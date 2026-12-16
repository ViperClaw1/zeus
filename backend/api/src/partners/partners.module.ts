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
import { AdminPartnerProfileController, PartnerProfileController } from './partner-profile.controller';
import { PartnerProfileRepository } from './partner-profile.repository';
import { PartnerProfileService } from './partner-profile.service';
import { PartnerReportController } from './partner-report.controller';
import { PartnerReportRepository } from './partner-report.repository';
import { PartnerReportService } from './partner-report.service';

/** Partner mode: opex, month close, accruals, payouts, home, Excel report, profile (spec partner-mode). */
@Module({
  imports: [LedgerModule],
  controllers: [
    AdminStationMonthsController,
    PartnerAccrualsController,
    AdminPartnerPayoutsController,
    PartnerPayoutsController,
    PartnerDashboardController,
    PartnerReportController,
    AdminPartnerProfileController,
    PartnerProfileController,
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
    PartnerProfileService,
    PartnerProfileRepository,
  ],
})
export class PartnersModule {}
