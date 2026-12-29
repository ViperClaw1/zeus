import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Put,
  Query,
  Res,
  StreamableFile,
  UploadedFile,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import type { Response } from 'express';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { MAX_PHOTO_BYTES, type Upload } from '../stations/station-photos.service';
import {
  SupportMessageEditDto,
  SupportMessageInputDto,
  SupportRatingDto,
  SupportTicketInputDto,
} from './dto/support.dto';
import { type Page, type SupportMessage, SupportService, type SupportTicket } from './support.service';

/** Spec support-chat. Clients and partners — own tickets only (id from the JWT, foreign → 404); admins — all. */
@Controller('support/tickets')
@Roles('client', 'partner', 'admin')
export class SupportController {
  constructor(private readonly support: SupportService) {}

  @Get()
  list(@CurrentUser() user: AuthUser, @Query('cursor') cursor?: string): Promise<Page<SupportTicket>> {
    return this.support.list(user, cursor);
  }

  /** 201 — a new ticket, 200 — the user's already open one. */
  @Post()
  @Roles('client', 'partner')
  async open(
    @CurrentUser() user: AuthUser,
    @Body() body: SupportTicketInputDto,
    @Res({ passthrough: true }) res: Response,
  ): Promise<SupportTicket> {
    const { ticket, created } = await this.support.open(user, body);
    res.status(created ? 201 : 200);
    return ticket;
  }

  @Get(':ticketId')
  get(@CurrentUser() user: AuthUser, @Param('ticketId', ParseUUIDPipe) id: string): Promise<SupportTicket> {
    return this.support.get(user, id);
  }

  @Get(':ticketId/messages')
  messages(
    @CurrentUser() user: AuthUser,
    @Param('ticketId', ParseUUIDPipe) id: string,
    @Query('cursor') cursor?: string,
  ): Promise<Page<SupportMessage>> {
    return this.support.messages(user, id, cursor);
  }

  /** multipart/form-data: `clientId`, `text` and/or `photo` (JPEG/PNG/WebP up to 5 MB). */
  @Post(':ticketId/messages')
  @UseInterceptors(FileInterceptor('photo', { limits: { fileSize: MAX_PHOTO_BYTES, files: 1 } }))
  send(
    @CurrentUser() user: AuthUser,
    @Param('ticketId', ParseUUIDPipe) id: string,
    @Body() body: SupportMessageInputDto,
    @UploadedFile() photo: Upload | undefined,
  ): Promise<SupportMessage> {
    return this.support.send(user, id, body, photo);
  }

  /** Own messages only, while the ticket is open. */
  @Patch(':ticketId/messages/:messageId')
  edit(
    @CurrentUser() user: AuthUser,
    @Param('ticketId', ParseUUIDPipe) id: string,
    @Param('messageId', ParseUUIDPipe) messageId: string,
    @Body() body: SupportMessageEditDto,
  ): Promise<SupportMessage> {
    return this.support.edit(user, id, messageId, body.text);
  }

  @Delete(':ticketId/messages/:messageId')
  delete(
    @CurrentUser() user: AuthUser,
    @Param('ticketId', ParseUUIDPipe) id: string,
    @Param('messageId', ParseUUIDPipe) messageId: string,
  ): Promise<SupportMessage> {
    return this.support.delete(user, id, messageId);
  }

  @Get(':ticketId/messages/:messageId/photo')
  async photo(
    @CurrentUser() user: AuthUser,
    @Param('ticketId', ParseUUIDPipe) id: string,
    @Param('messageId', ParseUUIDPipe) messageId: string,
  ): Promise<StreamableFile> {
    const { body, type } = await this.support.photo(user, id, messageId);
    return new StreamableFile(body, { type });
  }

  @Post(':ticketId/close')
  @HttpCode(200)
  close(@CurrentUser() user: AuthUser, @Param('ticketId', ParseUUIDPipe) id: string): Promise<SupportTicket> {
    return this.support.close(user, id);
  }

  @Put(':ticketId/rating')
  @Roles('client', 'partner')
  rate(
    @CurrentUser() user: AuthUser,
    @Param('ticketId', ParseUUIDPipe) id: string,
    @Body() body: SupportRatingDto,
  ): Promise<SupportTicket> {
    return this.support.rate(user, id, body.rating);
  }
}
