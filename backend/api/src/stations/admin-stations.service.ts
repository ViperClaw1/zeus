import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { ProblemException } from '../common/problem';
import { OcppCommands } from '../sessions/ocpp-commands';
import { AdminStationsRepository, type AdminExtras } from './admin-stations.repository';
import type { StationInputDto } from './dto/station-input.dto';
import { StationsRepository, type StationRow } from './stations.repository';
import { card, StationsService, type Station } from './stations.service';

/** The station's own data: also the before/after JSON of its audit rows. */
export interface AdminStationData extends Station {
  stationNo: number;
  ocppId: string;
  partnerId: string | null;
  partnerRateBp: number | null;
}

/** OpenAPI `AdminStation`. */
export type AdminStation = AdminStationData & AdminExtras;

export const snapshot = (row: StationRow): AdminStationData => ({
  ...card(row),
  stationNo: row.number,
  ocppId: row.ocppId,
  partnerId: row.partnerId,
  partnerRateBp: row.partnerRateBp,
});

@Injectable()
export class AdminStationsService {
  private readonly logger = new Logger(AdminStationsService.name);

  constructor(
    private readonly repo: AdminStationsRepository,
    private readonly stations: StationsRepository,
    private readonly live: StationsService,
    private readonly commands: OcppCommands,
  ) {}

  async list(): Promise<AdminStation[]> {
    return this.admin(await this.stations.list());
  }

  async get(id: string): Promise<AdminStation> {
    const row = await this.stations.find(id);
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return this.one(row);
  }

  async create(actorId: string, input: StationInputDto): Promise<AdminStation> {
    await this.check(input);
    return this.saved(await this.unique(() => this.repo.create(input, { actorId, snapshot })));
  }

  async update(actorId: string, id: string, input: StationInputDto): Promise<AdminStation> {
    await this.check(input);
    const row = await this.unique(() => this.repo.update(id, input, { actorId, snapshot }));
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return this.saved(row);
  }

  /**
   * The station may have been connected before it (or a new connector, or ocppId)
   * was entered here: those events were dropped, so ask the adapter for them again.
   */
  private async saved(row: StationRow): Promise<AdminStation> {
    await this.commands.resendState(row.ocppId).catch((e: unknown) => {
      // Saved already: an error now would only make the admin repeat it.
      this.logger.error(`resend state of ${row.ocppId}: ${String(e)}`);
    });
    return this.one(row);
  }

  /** Sessions in progress keep the price they started with (`charging_sessions.price_per_kwh`). */
  async setPrice(actorId: string, ids: string[], pricePerKwh: number): Promise<AdminStation[]> {
    const rows = await this.repo.setPrice(ids, BigInt(pricePerKwh), actorId);
    if (!rows) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return this.admin(rows);
  }

  /** Rows → `AdminStation`: live link status plus partner name and sessions in progress. */
  async admin(rows: StationRow[]): Promise<AdminStation[]> {
    const [live, extras] = await Promise.all([this.live.live(rows), this.repo.extras(rows.map((r) => r.id))]);
    return live.map((row) => ({
      ...snapshot(row),
      ...(extras.get(row.id) ?? { partnerName: null, activeSessions: [] }),
    }));
  }

  async one(row: StationRow): Promise<AdminStation> {
    return (await this.admin([row]))[0]!;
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
