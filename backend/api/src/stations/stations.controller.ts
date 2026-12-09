import { Controller, Get, Param, ParseUUIDPipe } from '@nestjs/common';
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
