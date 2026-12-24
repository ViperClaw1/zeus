import { IsInt, IsString, IsUUID, Max, MaxLength, Min } from 'class-validator';

/** OpenAPI `createRefund` body. The limit (what is left to refund) is checked in the service. */
export class RefundInputDto {
  @IsUUID() sessionId!: string;
  @IsInt() @Min(1) @Max(Number.MAX_SAFE_INTEGER) amount!: number;
  @IsString() @MaxLength(500) reason!: string;
}
