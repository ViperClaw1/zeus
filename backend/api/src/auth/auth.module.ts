import { Module } from '@nestjs/common';
import { APP_GUARD } from '@nestjs/core';
import { JwtModule } from '@nestjs/jwt';
import { ThrottlerModule } from '@nestjs/throttler';
import { ENV, Env } from '../config/env';
import { AuthController } from './auth.controller';
import { JwtAuthGuard, RolesGuard } from './auth.guards';
import { AuthRepository } from './auth.repository';
import { ACCESS_TTL_SEC, AuthService } from './auth.service';
import { OtpService } from './otp.service';
import { FakeSmsProvider, SmsProvider } from './providers/sms.provider';
import { SmsService } from './sms.service';

@Module({
  imports: [
    JwtModule.registerAsync({
      global: true,
      inject: [ENV],
      useFactory: (env: Env) => ({
        secret: env.jwtAccessSecret,
        signOptions: { expiresIn: ACCESS_TTL_SEC },
      }),
    }),
    // ponytail: in-memory per-IP counters — fine for one API instance
    // (ADR-0008); switch to a Redis storage when the API is scaled out.
    ThrottlerModule.forRoot([{ ttl: 60_000, limit: 30 }]),
  ],
  controllers: [AuthController],
  providers: [
    AuthService,
    AuthRepository,
    OtpService,
    SmsService,
    // Real provider is chosen here once it exists (ADR-0014); env.ts refuses
    // to start without OTP_TEST_MODE until then.
    { provide: SmsProvider, useClass: FakeSmsProvider },
    { provide: APP_GUARD, useClass: JwtAuthGuard },
    { provide: APP_GUARD, useClass: RolesGuard },
  ],
})
export class AuthModule {}
