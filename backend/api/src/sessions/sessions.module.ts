import { Module } from '@nestjs/common';
import { LedgerModule } from '../ledger/ledger.module';
import { PushModule } from '../push/push.module';
import { RealtimeModule } from '../realtime/realtime.module';
import { CommandResultsConsumer } from './command-results.consumer';
import { OcppCommands } from './ocpp-commands';
import { SessionsController } from './sessions.controller';
import { SessionsRepository } from './sessions.repository';
import { SessionsService } from './sessions.service';

/** Charging sessions (spec charging-session). */
@Module({
  imports: [LedgerModule, RealtimeModule, PushModule],
  controllers: [SessionsController],
  providers: [SessionsService, SessionsRepository, OcppCommands, CommandResultsConsumer],
  exports: [SessionsService, OcppCommands],
})
export class SessionsModule {}
