import { Module } from '@nestjs/common';
import { PushModule } from '../push/push.module';
import { RealtimeModule } from '../realtime/realtime.module';
import { StationsModule } from '../stations/stations.module';
import { SupportController } from './support.controller';
import { SupportRepository } from './support.repository';
import { SupportService } from './support.service';

/** Spec support-chat: tickets, messages with photos (private storage), WS `/v1/ws/support/{id}`. */
@Module({
  imports: [PushModule, RealtimeModule, StationsModule],
  controllers: [SupportController],
  providers: [SupportService, SupportRepository],
})
export class SupportModule {}
