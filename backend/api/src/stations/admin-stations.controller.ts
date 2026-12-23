import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Post,
  Put,
  Query,
  UploadedFile,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { SessionsService, type AdminSessionPage } from '../sessions/sessions.service';
import { AdminStationsService, type AdminStation } from './admin-stations.service';
import { StationInputDto } from './dto/station-input.dto';
import { StationCommandsService, type CommandOutcome } from './station-commands.service';
import { MAX_PHOTO_BYTES, StationPhotosService, type Upload } from './station-photos.service';

/** Admins only; the accountant reads stations to pick one for opex and reports. */
@Controller('admin/stations')
@Roles('admin')
export class AdminStationsController {
  constructor(
    private readonly stations: AdminStationsService,
    private readonly photos: StationPhotosService,
    private readonly commands: StationCommandsService,
    private readonly sessions: SessionsService,
  ) {}

  @Get()
  @Roles('admin', 'accountant')
  list(): Promise<AdminStation[]> {
    return this.stations.list();
  }

  @Get(':stationId')
  @Roles('admin', 'accountant')
  get(@Param('stationId', ParseUUIDPipe) id: string): Promise<AdminStation> {
    return this.stations.get(id);
  }

  /** Newest first, 20 per page, with who charged; the station is checked first (404). */
  @Get(':stationId/sessions')
  async sessionsOf(
    @Param('stationId', ParseUUIDPipe) id: string,
    @Query('cursor') cursor?: string,
  ): Promise<AdminSessionPage> {
    await this.stations.get(id);
    return this.sessions.listWithClients(id, cursor);
  }

  @Post()
  create(@CurrentUser() admin: AuthUser, @Body() body: StationInputDto): Promise<AdminStation> {
    return this.stations.create(admin.id, body);
  }

  @Put(':stationId')
  update(
    @CurrentUser() admin: AuthUser,
    @Param('stationId', ParseUUIDPipe) id: string,
    @Body() body: StationInputDto,
  ): Promise<AdminStation> {
    return this.stations.update(admin.id, id, body);
  }

  @Post(':stationId/reset')
  @HttpCode(200)
  reset(@CurrentUser() admin: AuthUser, @Param('stationId', ParseUUIDPipe) id: string): Promise<CommandOutcome> {
    return this.commands.reset(admin.id, id);
  }

  @Post(':stationId/connectors/:connectorId/unlock')
  @HttpCode(200)
  unlock(
    @CurrentUser() admin: AuthUser,
    @Param('stationId', ParseUUIDPipe) id: string,
    @Param('connectorId', ParseUUIDPipe) connectorId: string,
  ): Promise<CommandOutcome> {
    return this.commands.unlock(admin.id, id, connectorId);
  }

  /** multipart/form-data, field `file`: JPEG / PNG / WebP up to 5 MB. */
  @Post(':stationId/photos')
  @UseInterceptors(FileInterceptor('file', { limits: { fileSize: MAX_PHOTO_BYTES, files: 1 } }))
  addPhoto(
    @CurrentUser() admin: AuthUser,
    @Param('stationId', ParseUUIDPipe) id: string,
    @UploadedFile() file: Upload | undefined,
  ): Promise<AdminStation> {
    return this.photos.add(admin.id, id, file);
  }

  @Delete(':stationId/photos/:photoId')
  @HttpCode(204)
  removePhoto(
    @CurrentUser() admin: AuthUser,
    @Param('stationId', ParseUUIDPipe) id: string,
    @Param('photoId') photoId: string,
  ): Promise<void> {
    return this.photos.remove(admin.id, id, photoId);
  }
}
