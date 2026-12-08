import { Role } from '@prisma/client';
import { IsIn, IsOptional, IsString, Matches } from 'class-validator';

// Mirrors OtpRequest / OtpVerifyRequest / RefreshRequest in openapi.yaml.

export class OtpRequestDto {
  @Matches(/^\+7\d{10}$/)
  phone!: string;
}

export class OtpVerifyRequestDto {
  @Matches(/^\+7\d{10}$/)
  phone!: string;

  @Matches(/^\d{6}$/)
  code!: string;

  @IsOptional()
  @IsIn(Object.values(Role))
  mode?: Role;
}

export class RefreshRequestDto {
  @IsString()
  refreshToken!: string;
}
