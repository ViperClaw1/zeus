import { IsDateString, IsEmail, IsOptional, IsString, Length, Matches } from 'class-validator';

/** OpenAPI `PartnerProfileInput`. Nullable fields may also be omitted. */
export class PartnerProfileInputDto {
  @IsString() @Length(1, 200) name!: string;
  @Matches(/^(\d{12}|\d{14})$/) taxId!: string;
  @IsOptional() @IsString() @Length(1, 200) contactName!: string | null;
  @IsOptional() @IsEmail() @Length(3, 200) email!: string | null;
  @IsString() @Length(1, 200) bankName!: string;
  @Matches(/^[A-Z0-9]{8,34}$/) bankAccount!: string;
  @IsString() @Length(1, 50) contractNumber!: string;
  @IsDateString({ strict: true }) @Length(10, 10) contractFrom!: string;
  @IsOptional() @IsDateString({ strict: true }) @Length(10, 10) contractTo!: string | null;
}
