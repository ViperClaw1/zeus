import { IsDateString, IsInt, IsString, Length, Max, Min } from 'class-validator';

/** OpenAPI `PayoutInput`. Money: integer tiyn, > 0. */
export class PayoutInputDto {
  @IsInt() @Min(1) @Max(Number.MAX_SAFE_INTEGER) amount!: number;
  @IsString() @Length(1, 50) reference!: string;
  @IsDateString({ strict: true }) @Length(10, 10) paidOn!: string;
}
