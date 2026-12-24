import { Module } from '@nestjs/common';
import { LedgerModule } from '../ledger/ledger.module';
import { StationsModule } from '../stations/stations.module';
import { AdminStationMonthsController, PartnerAccrualsController } from './partner-accruals.controller';
import { PartnerAccrualsRepository } from './partner-accruals.repository';
import { PartnerAccrualsService } from './partner-accruals.service';
import { AdminPartnerDashboardController, PartnerDashboardController } from './partner-dashboard.controller';
import { PartnerDashboardRepository } from './partner-dashboard.repository';
import { PartnerDashboardService } from './partner-dashboard.service';
import { AdminPartnerDocumentsController, PartnerDocumentsController } from './partner-documents.controller';
import { PartnerDocumentsRepository } from './partner-documents.repository';
import { PartnerDocumentsService } from './partner-documents.service';
import { AdminPartnerPayoutsController, PartnerPayoutsController } from './partner-payouts.controller';
import { PartnerPayoutsRepository } from './partner-payouts.repository';
import { PartnerPayoutsService } from './partner-payouts.service';
import { AdminPartnerProfileController, PartnerProfileController } from './partner-profile.controller';
import { PartnerProfileRepository } from './partner-profile.repository';
import { PartnerProfileService } from './partner-profile.service';
import { AdminReportController, PartnerReportController } from './partner-report.controller';
import { PartnerReportRepository } from './partner-report.repository';
import { PartnerReportService } from './partner-report.service';

/** Partner mode: opex, month close, accruals, payouts, home, Excel report, profile, documents (spec partner-mode). */
@Module({
  imports: [LedgerModule, StationsModule],
  controllers: [
    AdminStationMonthsController,
    PartnerAccrualsController,
    AdminPartnerPayoutsController,
    PartnerPayoutsController,
    PartnerDashboardController,
    AdminPartnerDashboardController,
    PartnerReportController,
    AdminReportController,
    AdminPartnerProfileController,
    PartnerProfileController,
    AdminPartnerDocumentsController,
    PartnerDocumentsController,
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
    PartnerDocumentsService,
    PartnerDocumentsRepository,
  ],
})
export class PartnersModule {}
