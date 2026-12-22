import { IsBoolean, IsInt, IsOptional, IsUUID, Max, Min } from 'class-validator';

/** Tiyn: 100–200 000 ₸ (spec wallet-payments). */
export const TOPUP_MIN = 10_000;
export const TOPUP_MAX = 20_000_000;

/**
 * OpenAPI `TopupInput`. The range is checked in the service (stable code
 * `amount_out_of_range`), here only the type.
 */
export class TopupInputDto {
  @IsInt() @Min(1) @Max(Number.MAX_SAFE_INTEGER) amount!: number;
  @IsOptional() @IsUUID() savedCardId?: string;
  @IsOptional() @IsBoolean() saveCard?: boolean;
}
