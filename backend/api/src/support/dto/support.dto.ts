import { SupportTopic } from '@prisma/client';
import { IsEnum, IsInt, IsOptional, IsString, IsUUID, Length, Max, Min } from 'class-validator';

/** OpenAPI `SupportTicketInput`. */
export class SupportTicketInputDto {
  @IsOptional() @IsEnum(SupportTopic) topic?: SupportTopic;
  @IsOptional() @IsUUID() sessionId?: string;
}

/** Text fields of the `sendSupportMessage` multipart form; the photo comes as `photo`. */
export class SupportMessageInputDto {
  @IsUUID() clientId!: string;
  @IsOptional() @IsString() @Length(1, 4000) text?: string;
}

/** Body of `editSupportMessage`. */
export class SupportMessageEditDto {
  @IsString() @Length(1, 4000) text!: string;
}

export class SupportRatingDto {
  @IsInt() @Min(1) @Max(5) rating!: number;
}
