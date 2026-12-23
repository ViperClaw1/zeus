import { Controller, Get, HttpStatus, Param, ParseUUIDPipe, Query } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { ProblemException } from '../common/problem';
import { PartnerDashboardService, type PartnerDashboard, type Period } from './partner-dashboard.service';

const PERIODS: readonly string[] = ['day', 'week', 'month'];

function period(raw: string): Period {
  if (!PERIODS.includes(raw)) throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
  return raw as Period;
}

/** Rule 3: only the partner's own stations; the id comes from the JWT. */
@Controller('partner/dashboard')
@Roles('partner')
export class PartnerDashboardController {
  constructor(private readonly dashboard: PartnerDashboardService) {}

  @Get()
  get(@CurrentUser() partner: AuthUser, @Query('period') raw = 'day'): Promise<PartnerDashboard> {
    return this.dashboard.get(partner.id, period(raw));
  }
}

/** Spec admin-panel «Кабинет партнёра»: what the partner sees on the home, for the admin. */
@Controller('admin/partners/:partnerId/dashboard')
@Roles('admin')
export class AdminPartnerDashboardController {
  constructor(private readonly dashboard: PartnerDashboardService) {}

  @Get()
  get(@Param('partnerId', ParseUUIDPipe) partnerId: string, @Query('period') raw = 'day'): Promise<PartnerDashboard> {
    return this.dashboard.getForAdmin(partnerId, period(raw));
  }
}
