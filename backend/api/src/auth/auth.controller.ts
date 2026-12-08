import { Body, Controller, HttpCode, Post, UseGuards } from '@nestjs/common';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import { Public } from './auth.decorators';
import { OtpRequestDto, OtpVerifyRequestDto, RefreshRequestDto } from './auth.dto';
import { AuthService, AuthTokens } from './auth.service';

/** Per-IP limit on top of the per-phone OTP limits (architecture §8). */
@Public()
@UseGuards(ThrottlerGuard)
@Throttle({ default: { limit: 30, ttl: 60_000 } })
@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post('otp')
  @HttpCode(204)
  requestOtp(@Body() dto: OtpRequestDto): Promise<void> {
    return this.auth.requestOtp(dto.phone);
  }

  @Post('partner/otp')
  @HttpCode(204)
  requestPartnerOtp(@Body() dto: OtpRequestDto): Promise<void> {
    return this.auth.requestPartnerOtp(dto.phone);
  }

  @Post('verify')
  @HttpCode(200)
  verify(@Body() dto: OtpVerifyRequestDto): Promise<AuthTokens> {
    return this.auth.verify(dto.phone, dto.code, dto.mode ?? 'client');
  }

  @Post('refresh')
  @HttpCode(200)
  refresh(@Body() dto: RefreshRequestDto): Promise<AuthTokens> {
    return this.auth.refresh(dto.refreshToken);
  }

  @Post('logout')
  @HttpCode(204)
  logout(@Body() dto: RefreshRequestDto): Promise<void> {
    return this.auth.logout(dto.refreshToken);
  }
}
