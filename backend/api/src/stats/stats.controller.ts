import { Controller, Get, Param, ParseUUIDPipe, Query } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { StatsService, type NetworkStats, type StationStats } from './stats.service';

@Controller('admin')
@Roles('admin', 'accountant')
export class AdminStatsController {
  constructor(private readonly stats: StatsService) {}

  @Get('stations/:stationId/stats')
  station(
    @Param('stationId', ParseUUIDPipe) id: string,
    @Query('period') period: string,
    @Query('date') date?: string,
  ): Promise<StationStats> {
    return this.stats.station(id, period, date);
  }

  @Get('stats')
  network(@Query('period') period: string, @Query('date') date?: string): Promise<NetworkStats> {
    return this.stats.network(period, date);
  }
}

/** Rule 3: only the partner's own station; the id comes from the JWT. */
@Controller('partner/stations/:stationId/stats')
@Roles('partner')
export class PartnerStatsController {
  constructor(private readonly stats: StatsService) {}

  @Get()
  station(
    @CurrentUser() partner: AuthUser,
    @Param('stationId', ParseUUIDPipe) id: string,
    @Query('period') period: string,
    @Query('date') date?: string,
  ): Promise<StationStats> {
    return this.stats.station(id, period, date, partner.id);
  }
}
