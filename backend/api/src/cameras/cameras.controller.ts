import { Body, Controller, Get, HttpCode, Param, ParseUUIDPipe, Post, UnauthorizedException } from '@nestjs/common';
import { Public, Roles } from '../auth/auth.decorators';
import { CamerasService, type CameraView, type StreamToken } from './cameras.service';

/** Spec cameras. */
@Controller('admin/cameras')
@Roles('admin')
export class AdminCamerasController {
  constructor(private readonly cameras: CamerasService) {}

  @Get()
  list(): Promise<CameraView[]> {
    return this.cameras.list();
  }

  @Post(':cameraId/stream-token')
  @HttpCode(200)
  streamToken(@Param('cameraId', ParseUUIDPipe) id: string): Promise<StreamToken> {
    return this.cameras.streamToken(id);
  }
}

/** Called by MediaMTX inside the compose network, not by clients: Caddy answers 404 to /api/v1/internal/*. */
@Controller('internal/media-auth')
@Public()
export class MediaAuthController {
  constructor(private readonly cameras: CamerasService) {}

  /** `unknown`: MediaMTX adds fields between versions, a DTO would reject them. */
  @Post()
  @HttpCode(204)
  async check(@Body() body: unknown): Promise<void> {
    if (!(await this.cameras.allowed(body))) throw new UnauthorizedException();
  }
}
