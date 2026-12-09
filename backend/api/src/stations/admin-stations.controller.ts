import { Body, Controller, Get, Param, ParseUUIDPipe, Post, Put } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { AdminStationsService, type AdminStation } from './admin-stations.service';
import { StationInputDto } from './dto/station-input.dto';

@Controller('admin/stations')
@Roles('admin')
export class AdminStationsController {
  constructor(private readonly stations: AdminStationsService) {}

  @Get()
  list(): Promise<AdminStation[]> {
    return this.stations.list();
  }

  @Get(':stationId')
  get(@Param('stationId', ParseUUIDPipe) id: string): Promise<AdminStation> {
    return this.stations.get(id);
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
}
