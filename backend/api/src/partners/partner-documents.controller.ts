import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Post,
  StreamableFile,
  UploadedFile,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { DocumentInputDto } from './dto/document-input.dto';
import { MAX_DOCUMENT_BYTES, PartnerDocumentsService, type PartnerDocument } from './partner-documents.service';

/** Spec partner-mode «Договор и условия»: the admin uploads and removes the partner's PDFs; the accountant sees the list. */
@Controller('admin/partners/:partnerId/documents')
@Roles('admin')
export class AdminPartnerDocumentsController {
  constructor(private readonly documents: PartnerDocumentsService) {}

  @Get()
  @Roles('admin', 'accountant')
  list(@Param('partnerId', ParseUUIDPipe) partnerId: string): Promise<PartnerDocument[]> {
    return this.documents.listForAdmin(partnerId);
  }

  /** multipart/form-data: `title` and `file` (PDF up to 10 MB). */
  @Post()
  @UseInterceptors(FileInterceptor('file', { limits: { fileSize: MAX_DOCUMENT_BYTES, files: 1 } }))
  add(
    @CurrentUser() admin: AuthUser,
    @Param('partnerId', ParseUUIDPipe) partnerId: string,
    @Body() body: DocumentInputDto,
    @UploadedFile() file: { buffer: Buffer; size: number } | undefined,
  ): Promise<PartnerDocument> {
    return this.documents.add(admin.id, partnerId, body.title, file);
  }

  @Delete(':documentId')
  @HttpCode(204)
  remove(
    @CurrentUser() admin: AuthUser,
    @Param('partnerId', ParseUUIDPipe) partnerId: string,
    @Param('documentId', ParseUUIDPipe) documentId: string,
  ): Promise<void> {
    return this.documents.remove(admin.id, partnerId, documentId);
  }
}

/** Rule 3: only the partner's own documents; the id comes from the JWT. */
@Controller('partner/documents')
@Roles('partner')
export class PartnerDocumentsController {
  constructor(private readonly documents: PartnerDocumentsService) {}

  @Get()
  list(@CurrentUser() partner: AuthUser): Promise<PartnerDocument[]> {
    return this.documents.list(partner.id);
  }

  @Get(':documentId')
  async file(
    @CurrentUser() partner: AuthUser,
    @Param('documentId', ParseUUIDPipe) documentId: string,
  ): Promise<StreamableFile> {
    const body = await this.documents.file(partner.id, documentId);
    // The title may hold any characters; the file name in the header is the id.
    return new StreamableFile(body, {
      type: 'application/pdf',
      disposition: `inline; filename="${documentId}.pdf"`,
    });
  }
}
