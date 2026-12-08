import { Module } from '@nestjs/common';
import { AuthModule } from './auth/auth.module';
import { HealthController } from './health/health.controller';
import { HealthRepository } from './health/health.repository';
import { HealthService } from './health/health.service';
import { InfraModule } from './infra/infra.module';
import { UsersModule } from './users/users.module';

@Module({
  imports: [InfraModule, AuthModule, UsersModule],
  controllers: [HealthController],
  providers: [HealthService, HealthRepository],
})
export class AppModule {}
