import { Module } from '@nestjs/common';
import { StationEventsConsumer } from './station-events.consumer';
import { StationsController } from './stations.controller';
import { StationsRepository } from './stations.repository';
import { StationsService } from './stations.service';

@Module({ controllers: [StationsController], providers: [StationsService, StationsRepository, StationEventsConsumer] })
export class StationsModule {}
