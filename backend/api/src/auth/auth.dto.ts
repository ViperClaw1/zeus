import { IsIn, IsOptional, IsString, Matches } from 'class-validator';
import { AUTH_MODES, type AuthMode, PHONE_PATTERN } from './auth.service';
import { SMS_LANGUAGES, type SmsLanguage } from './sms-templates';

// Mirrors OtpRequest / OtpVerifyRequest / RefreshRequest in openapi.yaml.

export class OtpRequestDto {
  @Matches(PHONE_PATTERN)
  phone!: string;

  @IsOptional()
  @IsIn(SMS_LANGUAGES)
  language?: SmsLanguage;
}

export class OtpVerifyRequestDto {
  @Matches(PHONE_PATTERN)
  phone!: string;

  @Matches(/^\d{6}$/)
  code!: string;

  @IsOptional()
  @IsIn(AUTH_MODES)
  mode?: AuthMode;
}

export class RefreshRequestDto {
  /** Absent from the admin: the token is in the `zeus_rt` cookie (ADR-0015). */
  @IsOptional()
  @IsString()
  refreshToken?: string;
}
