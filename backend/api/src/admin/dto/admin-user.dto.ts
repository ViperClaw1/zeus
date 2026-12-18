import { Role } from '@prisma/client';
import { IsBoolean, IsIn, IsString, Length, Matches, ValidateIf } from 'class-validator';
import { PHONE_PATTERN } from '../../auth/auth.service';

/** Not blank; the service trims it. */
const NAME = /\S/;

/** OpenAPI `AdminUserInput`. */
export class AdminUserInputDto {
  @Matches(PHONE_PATTERN) phone!: string;
  @IsIn(Object.values(Role)) role!: Role;
  @ValidateIf((_, v) => v !== null && v !== undefined)
  @IsString()
  @Length(1, 200)
  @Matches(NAME)
  name?: string | null;
}

/** OpenAPI `AdminUserUpdate`. */
export class AdminUserUpdateDto {
  @ValidateIf((_, v) => v !== null)
  @IsString()
  @Length(1, 200)
  @Matches(NAME)
  name!: string | null;
  @IsBoolean() blocked!: boolean;
}
