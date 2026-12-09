import { Module } from '@nestjs/common';
import { AdminStationsController } from './admin-stations.controller';
import { AdminStationsRepository } from './admin-stations.repository';
import { AdminStationsService } from './admin-stations.service';
import { StationEventsConsumer } from './station-events.consumer';
import { PartnerStationsController, StationsController } from './stations.controller';
import { StationsRepository } from './stations.repository';
import { StationsService } from './stations.service';

@Module({
  controllers: [StationsController, PartnerStationsController, AdminStationsController],
  providers: [
    StationsService,
    StationsRepository,
    StationEventsConsumer,
    AdminStationsService,
    AdminStationsRepository,
  ],
})
export class StationsModule {}
