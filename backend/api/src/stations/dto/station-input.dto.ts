import { ConnectorType, CurrentType } from '@prisma/client';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsBoolean,
  IsIn,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  Length,
  Matches,
  Max,
  MaxLength,
  Min,
  ValidateIf,
  ValidateNested,
} from 'class-validator';

// Mirrors StationInput / ConnectorInput / Tariff in openapi.yaml.

export class ConnectorInputDto {
  @IsInt() @Min(1) @Max(32) ocppConnectorId!: number;
  @IsIn(Object.values(ConnectorType)) type!: ConnectorType;
  @IsIn(Object.values(CurrentType)) currentType!: CurrentType;
  @IsNumber() @Min(0.1) @Max(1000) powerKw!: number;
}

/** Money: integer tiyn; JSON numbers are exact up to 2^53. */
export class TariffDto {
  @IsInt() @Min(0) @Max(Number.MAX_SAFE_INTEGER) pricePerKwh!: number;
  @IsOptional() @IsInt() @Min(0) @Max(Number.MAX_SAFE_INTEGER) idleFeePerMinute?: number;
}

export class StationInputDto {
  @IsInt() @Min(1) stationNo!: number;
  @IsString() @Length(1, 100) name!: string;
  @IsOptional() @IsString() @MaxLength(200) address?: string;
  @IsNumber() @Min(-90) @Max(90) lat!: number;
  @IsNumber() @Min(-180) @Max(180) lon!: number;
  @Matches(/^[A-Za-z0-9_.-]{1,48}$/) ocppId!: string;
  @IsBoolean() enabled!: boolean;
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsUUID() partnerId?: string | null;
  @IsOptional() @ValidateIf((_, v) => v !== null) @IsInt() @Min(0) @Max(10_000) partnerRateBp?: number | null;
  @ValidateNested() @Type(() => TariffDto) tariff!: TariffDto;
  /** null / absent — no barrier; [] — barrier, number not known yet. */
  @IsOptional()
  @ValidateIf((_, v) => v !== null)
  @IsArray()
  @ArrayMaxSize(5)
  @Matches(/^\+7\d{10}$/, { each: true })
  barrierPhones?: string[] | null;
  @ArrayMinSize(1)
  @ArrayMaxSize(32)
  @ValidateNested({ each: true })
  @Type(() => ConnectorInputDto)
  connectors!: ConnectorInputDto[];
}
