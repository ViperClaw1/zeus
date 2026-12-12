import { Controller, Get, HttpCode, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { StationCommandsService, type CommandOutcome } from './station-commands.service';
import { StationsService, type Station, type StationSummary } from './stations.service';

/** Any signed-in role: the map is the client's home, admin and partner see it too. */
@Controller('stations')
export class StationsController {
  constructor(private readonly stations: StationsService) {}

  @Get()
  list(): Promise<StationSummary[]> {
    return this.stations.list();
  }

  @Get(':stationId')
  get(@Param('stationId', ParseUUIDPipe) id: string): Promise<Station> {
    return this.stations.get(id);
  }
}

/** Spec partner-mode: a partner sees only own stations; the id comes from the JWT, never from the request. */
@Controller('partner/stations')
@Roles('partner')
export class PartnerStationsController {
  constructor(
    private readonly stations: StationsService,
    private readonly commands: StationCommandsService,
  ) {}

  @Get()
  list(@CurrentUser() partner: AuthUser): Promise<StationSummary[]> {
    return this.stations.list(partner.id);
  }

  @Post(':stationId/reset')
  @HttpCode(200)
  reset(@CurrentUser() partner: AuthUser, @Param('stationId', ParseUUIDPipe) id: string): Promise<CommandOutcome> {
    return this.commands.reset(partner.id, id, partner.id);
  }
}
