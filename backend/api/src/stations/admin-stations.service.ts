import { HttpStatus, Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { ProblemException } from '../common/problem';
import { AdminStationsRepository } from './admin-stations.repository';
import type { StationInputDto } from './dto/station-input.dto';
import { StationsRepository, type StationRow } from './stations.repository';
import { card, StationsService, type Station } from './stations.service';

/** OpenAPI `AdminStation`. */
export interface AdminStation extends Station {
  stationNo: number;
  ocppId: string;
  partnerId: string | null;
  partnerRateBp: number | null;
}

export const toAdmin = (row: StationRow): AdminStation => ({
  ...card(row),
  stationNo: row.number,
  ocppId: row.ocppId,
  partnerId: row.partnerId,
  partnerRateBp: row.partnerRateBp,
});

@Injectable()
export class AdminStationsService {
  constructor(
    private readonly repo: AdminStationsRepository,
    private readonly stations: StationsRepository,
    private readonly live: StationsService,
  ) {}

  async list(): Promise<AdminStation[]> {
    return (await this.live.live(await this.stations.list())).map(toAdmin);
  }

  async get(id: string): Promise<AdminStation> {
    const row = await this.stations.find(id);
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return toAdmin((await this.live.live([row]))[0] ?? row);
  }

  async create(actorId: string, input: StationInputDto): Promise<AdminStation> {
    await this.check(input);
    return toAdmin(await this.unique(() => this.repo.create(input, { actorId, snapshot: toAdmin })));
  }

  async update(actorId: string, id: string, input: StationInputDto): Promise<AdminStation> {
    await this.check(input);
    const row = await this.unique(() => this.repo.update(id, input, { actorId, snapshot: toAdmin }));
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return toAdmin(row);
  }

  private async check(input: StationInputDto): Promise<void> {
    const ids = input.connectors.map((c) => c.ocppConnectorId);
    if (new Set(ids).size !== ids.length) throw new ProblemException(HttpStatus.BAD_REQUEST, 'duplicate_connector');
    // A partner station without a share would silently accrue 0; a share without a partner has no payee.
    if (!input.partnerId !== (input.partnerRateBp === undefined || input.partnerRateBp === null)) {
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'partner_rate_mismatch');
    }
    if (input.partnerId && !(await this.repo.isPartner(input.partnerId))) {
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'partner_not_found');
    }
  }

  /**
   * Taken `number` / `ocppId` → 409 instead of 500. A removed connector that
   * has charging sessions is kept by the FK (history) → 409 `connector_in_use`.
   */
  private async unique<T>(write: () => Promise<T>): Promise<T> {
    try {
      return await write();
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        throw new ProblemException(HttpStatus.CONFLICT, 'station_exists');
      }
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2003') {
        throw new ProblemException(HttpStatus.CONFLICT, 'connector_in_use');
      }
      throw e;
    }
  }
}
