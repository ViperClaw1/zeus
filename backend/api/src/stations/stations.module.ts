import { Module } from '@nestjs/common';
import { ENV, type Env } from '../config/env';
import { PushModule } from '../push/push.module';
import { RealtimeModule } from '../realtime/realtime.module';
import { SessionsModule } from '../sessions/sessions.module';
import { DisabledPhotoStorage, PHOTO_STORAGE, S3PhotoStorage } from './providers/photo-storage';
import { StationCommandsService } from './station-commands.service';
import { StationPhotosService } from './station-photos.service';
import { AdminStationsController } from './admin-stations.controller';
import { AdminStationsRepository } from './admin-stations.repository';
import { AdminStationsService } from './admin-stations.service';
import { AdminTariffsController } from './admin-tariffs.controller';
import { StationEventsConsumer } from './station-events.consumer';
import { StationOfflineService } from './station-offline.service';
import { PartnerStationsController, StationsController } from './stations.controller';
import { StationsRepository } from './stations.repository';
import { StationsService } from './stations.service';

@Module({
  imports: [SessionsModule, RealtimeModule, PushModule],
  controllers: [StationsController, PartnerStationsController, AdminStationsController, AdminTariffsController],
  providers: [
    StationsService,
    StationsRepository,
    StationEventsConsumer,
    StationOfflineService,
    AdminStationsService,
    AdminStationsRepository,
    StationPhotosService,
    StationCommandsService,
    {
      provide: PHOTO_STORAGE,
      inject: [ENV],
      useFactory: (env: Env) => (env.s3 ? new S3PhotoStorage(env.s3) : new DisabledPhotoStorage()),
    },
  ],
  // Partner documents keep their PDFs in the same storage, under the private `partners/` prefix.
  exports: [PHOTO_STORAGE],
})
export class StationsModule {}
