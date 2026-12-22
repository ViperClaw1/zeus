import { Module } from '@nestjs/common';
import { PushModule } from '../push/push.module';
import { RealtimeModule } from '../realtime/realtime.module';
import { StationsModule } from '../stations/stations.module';
import { SupportAdminController } from './support-admin.controller';
import { SupportAdminRepository } from './support-admin.repository';
import { SupportAdminService } from './support-admin.service';
import { SupportController } from './support.controller';
import { SupportRepository } from './support.repository';
import { SupportService } from './support.service';

/** Spec support-chat: tickets, messages with photos (private storage), WS `/v1/ws/support/{id}`. */
@Module({
  imports: [PushModule, RealtimeModule, StationsModule],
  controllers: [SupportController, SupportAdminController],
  providers: [SupportService, SupportRepository, SupportAdminService, SupportAdminRepository],
})
export class SupportModule {}
