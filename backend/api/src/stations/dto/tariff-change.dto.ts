import { ArrayMaxSize, ArrayMinSize, ArrayUnique, IsInt, IsUUID, Max, Min } from 'class-validator';

/** OpenAPI `TariffChange`. Money: integer tiyn, > 0 — a slip must not make the network free. */
export class TariffChangeDto {
  @ArrayMinSize(1) @ArrayMaxSize(500) @ArrayUnique() @IsUUID(undefined, { each: true }) stationIds!: string[];
  @IsInt() @Min(1) @Max(Number.MAX_SAFE_INTEGER) pricePerKwh!: number;
}
