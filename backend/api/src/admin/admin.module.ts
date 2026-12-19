import { Module } from '@nestjs/common';
import { SessionsModule } from '../sessions/sessions.module';
import { AdminAuditController } from './admin-audit.controller';
import { AdminAuditRepository } from './admin-audit.repository';
import { AdminAuditService } from './admin-audit.service';
import { AdminUsersController } from './admin-users.controller';
import { AdminUsersRepository } from './admin-users.repository';
import { AdminUsersService } from './admin-users.service';

/** Admin panel «Пользователи» and «Журнал аудита» (spec admin-panel). Exports the money check for `DELETE /me`. */
@Module({
  imports: [SessionsModule],
  controllers: [AdminUsersController, AdminAuditController],
  providers: [AdminUsersService, AdminUsersRepository, AdminAuditService, AdminAuditRepository],
  exports: [AdminUsersService],
})
export class AdminModule {}
