import { Module } from '@nestjs/common';
import { AdminStatsController, PartnerStatsController } from './stats.controller';
import { StatsRepository } from './stats.repository';
import { StatsService } from './stats.service';

/** Revenue and energy by hour, day and month (specs admin-panel, partner-mode). */
@Module({
  controllers: [AdminStatsController, PartnerStatsController],
  providers: [StatsService, StatsRepository],
})
export class StatsModule {}
