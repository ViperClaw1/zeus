import { IsString, Length } from 'class-validator';

/** Text field of the `addPartnerDocument` multipart form; the file comes as `file`. */
export class DocumentInputDto {
  @IsString() @Length(1, 100) title!: string;
}
