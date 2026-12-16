import { Controller, Get, HttpStatus, Query } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { ProblemException } from '../common/problem';
import { PartnerDashboardService, type PartnerDashboard, type Period } from './partner-dashboard.service';

const PERIODS: readonly string[] = ['day', 'week', 'month'];

/** Rule 3: only the partner's own stations; the id comes from the JWT. */
@Controller('partner/dashboard')
@Roles('partner')
export class PartnerDashboardController {
  constructor(private readonly dashboard: PartnerDashboardService) {}

  @Get()
  get(@CurrentUser() partner: AuthUser, @Query('period') period = 'day'): Promise<PartnerDashboard> {
    if (!PERIODS.includes(period)) throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    return this.dashboard.get(partner.id, period as Period);
  }
}
