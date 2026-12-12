import { HttpStatus, Injectable } from '@nestjs/common';
import { ProblemException } from '../common/problem';
import { OcppCommands, type CommandResult, type OcppCommand } from '../sessions/ocpp-commands';
import { AdminStationsRepository } from './admin-stations.repository';
import { StationsRepository } from './stations.repository';
import { StationsService } from './stations.service';

/** OpenAPI `CommandOutcome`. */
export interface CommandOutcome {
  status: 'accepted' | 'rejected' | 'failed';
  reason?: string;
}

const outcome = (r: CommandResult): CommandOutcome => ({
  status: r.status.toLowerCase() as CommandOutcome['status'],
  ...(r.reason ? { reason: r.reason } : {}),
});

/** Remote Reset / UnlockConnector from the admin panel and the partner app (spec admin-panel, partner-mode). */
@Injectable()
export class StationCommandsService {
  constructor(
    private readonly stations: StationsRepository,
    private readonly live: StationsService,
    private readonly commands: OcppCommands,
    private readonly audit: AdminStationsRepository,
  ) {}

  /** `partnerId` set → only that partner's station, a foreign one is 404. */
  async reset(actorId: string, stationId: string, partnerId?: string): Promise<CommandOutcome> {
    const station = await this.online(stationId, partnerId);
    return this.run(actorId, 'station.reset', stationId, {
      type: 'Reset',
      stationId: station.ocppId,
      resetType: 'Soft',
    });
  }

  async unlock(actorId: string, stationId: string, connectorId: string): Promise<CommandOutcome> {
    const station = await this.online(stationId);
    const connector = station.connectors.find((c) => c.id === connectorId);
    if (!connector) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return this.run(actorId, 'connector.unlock', connectorId, {
      type: 'UnlockConnector',
      stationId: station.ocppId,
      connectorId: connector.ocppConnectorId,
    });
  }

  private async online(id: string, partnerId?: string) {
    const row = await this.stations.find(id);
    if (!row || (partnerId !== undefined && row.partnerId !== partnerId)) {
      throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    }
    const [station] = await this.live.live([row]);
    if (!station?.online) throw new ProblemException(HttpStatus.CONFLICT, 'station_offline');
    return station;
  }

  /** Audited with the station's answer: who pressed it matters most when it went wrong. */
  private async run(actorId: string, action: string, entityId: string, cmd: OcppCommand): Promise<CommandOutcome> {
    const result = outcome(await this.commands.request(cmd));
    await this.audit.audit({ actorId, action, entityId, after: result });
    return result;
  }
}
