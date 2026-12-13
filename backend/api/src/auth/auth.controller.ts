import { Body, Controller, HttpCode, HttpStatus, Inject, Post, Req, Res, UseGuards } from '@nestjs/common';
import { Throttle, ThrottlerGuard } from '@nestjs/throttler';
import { Role } from '@prisma/client';
import type { Request, Response } from 'express';
import { ProblemException } from '../common/problem';
import { ENV, Env } from '../config/env';
import { assertCookieOrigin, readCookie, REFRESH_COOKIE, refreshCookieOptions } from './auth.cookie';
import { Public } from './auth.decorators';
import { OtpRequestDto, OtpVerifyRequestDto, RefreshRequestDto } from './auth.dto';
import { AuthService, AuthTokens } from './auth.service';

/** `refreshToken: null` when it went to the `zeus_rt` cookie (admin, ADR-0015). */
type AuthTokensBody = Omit<AuthTokens, 'refreshToken'> & { refreshToken: string | null };

/** Per-IP limit on top of the per-phone OTP limits (architecture §8). */
@Public()
@UseGuards(ThrottlerGuard)
@Throttle({ default: { limit: 30, ttl: 60_000 } })
@Controller('auth')
export class AuthController {
  constructor(
    private readonly auth: AuthService,
    @Inject(ENV) private readonly env: Env,
  ) {}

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
  async verify(@Body() dto: OtpVerifyRequestDto, @Res({ passthrough: true }) res: Response): Promise<AuthTokensBody> {
    const tokens = await this.auth.verify(dto.phone, dto.code, dto.mode ?? Role.client);
    return dto.mode === Role.admin ? this.toCookie(tokens, res) : tokens;
  }

  /** Token in the body (mobile) as before; without it — from the cookie, answered with a new cookie. */
  @Post('refresh')
  @HttpCode(200)
  async refresh(
    // Express 5 leaves the body undefined when there is none (the admin sends none).
    @Body() dto: RefreshRequestDto = {},
    @Req() req: Request,
    @Res({ passthrough: true }) res: Response,
  ): Promise<AuthTokensBody> {
    if (dto.refreshToken) return this.auth.refresh(dto.refreshToken);
    const cookie = this.cookieToken(req);
    if (!cookie) throw new ProblemException(HttpStatus.UNAUTHORIZED, 'refresh_invalid');
    return this.toCookie(await this.auth.refresh(cookie), res);
  }

  @Post('logout')
  @HttpCode(204)
  async logout(
    @Body() dto: RefreshRequestDto = {},
    @Req() req: Request,
    @Res({ passthrough: true }) res: Response,
  ): Promise<void> {
    if (dto.refreshToken) return this.auth.logout(dto.refreshToken);
    const cookie = this.cookieToken(req);
    if (!cookie) return;
    await this.auth.logout(cookie);
    res.cookie(REFRESH_COOKIE, '', refreshCookieOptions(this.env, 0));
  }

  private cookieToken(req: Request): string | undefined {
    const token = readCookie(req.headers.cookie, REFRESH_COOKIE);
    if (token) assertCookieOrigin(req, this.env);
    return token;
  }

  private toCookie(tokens: AuthTokens, res: Response): AuthTokensBody {
    res.cookie(REFRESH_COOKIE, tokens.refreshToken, refreshCookieOptions(this.env));
    return { ...tokens, refreshToken: null };
  }
}
