import { IsInt, IsString, Length, Max, Min } from 'class-validator';

/** OpenAPI `OpexInput`. Money: integer tiyn, > 0. */
export class OpexInputDto {
  @IsString() @Length(1, 100) item!: string;
  @IsInt() @Min(1) @Max(Number.MAX_SAFE_INTEGER) amount!: number;
}
