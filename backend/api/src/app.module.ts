import { Module } from '@nestjs/common';
import { AuthModule } from './auth/auth.module';
import { CamerasModule } from './cameras/cameras.module';
import { HealthController } from './health/health.controller';
import { HealthRepository } from './health/health.repository';
import { HealthService } from './health/health.service';
import { MetricsService } from './health/metrics.service';
import { InfraModule } from './infra/infra.module';
import { PartnersModule } from './partners/partners.module';
import { FiscalModule } from './fiscal/fiscal.module';
import { PaymentsModule } from './payments/payments.module';
import { SupportModule } from './support/support.module';
import { StationsModule } from './stations/stations.module';
import { StatsModule } from './stats/stats.module';
import { UsersModule } from './users/users.module';
import { WalletModule } from './wallet/wallet.module';

@Module({
  imports: [
    InfraModule,
    AuthModule,
    UsersModule,
    StationsModule,
    WalletModule,
    PaymentsModule,
    FiscalModule,
    SupportModule,
    PartnersModule,
    StatsModule,
    CamerasModule,
  ],
  controllers: [HealthController],
  providers: [HealthService, HealthRepository, MetricsService],
})
export class AppModule {}
