import { Type } from 'class-transformer';
import { IsInt, IsOptional, IsUUID, Max, Min, ValidateNested } from 'class-validator';

// Mirrors StartSessionRequest in openapi.yaml. "Exactly one of" is checked in the service.

export class SessionLimitDto {
  /** Tiyn; JSON numbers are exact up to 2^53. */
  @IsOptional() @IsInt() @Min(1) @Max(Number.MAX_SAFE_INTEGER) amount?: number;
  @IsOptional() @IsInt() @Min(1000) @Max(1_000_000) energyWh?: number;
}

export class StartSessionDto {
  @IsUUID() connectorId!: string;
  @ValidateNested() @Type(() => SessionLimitDto) limit!: SessionLimitDto;
}
