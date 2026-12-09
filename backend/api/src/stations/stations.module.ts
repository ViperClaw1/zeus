import { Module } from '@nestjs/common';
import { StationEventsConsumer } from './station-events.consumer';
import { PartnerStationsController, StationsController } from './stations.controller';
import { StationsRepository } from './stations.repository';
import { StationsService } from './stations.service';

@Module({
  controllers: [StationsController, PartnerStationsController],
  providers: [StationsService, StationsRepository, StationEventsConsumer],
})
export class StationsModule {}
