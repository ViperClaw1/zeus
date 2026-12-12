import { Controller, Get, HttpCode, Param, ParseUUIDPipe, Post, Query } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { SessionsService, type SessionPage } from '../sessions/sessions.service';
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
    private readonly sessions: SessionsService,
  ) {}

  @Get()
  list(@CurrentUser() partner: AuthUser): Promise<StationSummary[]> {
    return this.stations.list(partner.id);
  }

  @Get(':stationId')
  get(@CurrentUser() partner: AuthUser, @Param('stationId', ParseUUIDPipe) id: string): Promise<Station> {
    return this.stations.get(id, partner.id);
  }

  /** Newest first, 20 per page; ownership is checked before any session is read. */
  @Get(':stationId/sessions')
  async sessionsOf(
    @CurrentUser() partner: AuthUser,
    @Param('stationId', ParseUUIDPipe) id: string,
    @Query('cursor') cursor?: string,
  ): Promise<SessionPage> {
    await this.stations.get(id, partner.id);
    return this.sessions.listForStation(id, cursor);
  }

  @Post(':stationId/reset')
  @HttpCode(200)
  reset(@CurrentUser() partner: AuthUser, @Param('stationId', ParseUUIDPipe) id: string): Promise<CommandOutcome> {
    return this.commands.reset(partner.id, id, partner.id);
  }
}
