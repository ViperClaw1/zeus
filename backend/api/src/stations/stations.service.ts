import { HttpStatus, Inject, Injectable } from '@nestjs/common';
import type Redis from 'ioredis';
import { ProblemException } from '../common/problem';
import { REDIS } from '../infra/infra.module';
import { CSMS_ALIVE_KEY } from './station-events';
import { StationsRepository, type StationRow } from './stations.repository';

/** OpenAPI `StationSummary`. */
export interface StationSummary {
  id: string;
  number: string;
  name: string;
  address?: string;
  lat: number;
  lon: number;
  online: boolean;
  maxPowerKw: number;
  availableConnectors: number;
  totalConnectors: number;
}

/** OpenAPI `Station`. Money is tiyn as a JSON integer (`Number` is exact below 2^53). */
export interface Station extends StationSummary {
  photos: string[];
  connectors: {
    id: string;
    ocppConnectorId: number;
    type: string;
    powerKw: number;
    currentType: string;
    status: string;
  }[];
  tariff: { pricePerKwh: number; idleFeePerMinute?: number };
}

@Injectable()
export class StationsService {
  constructor(
    private readonly repo: StationsRepository,
    @Inject(REDIS) private readonly redis: Redis,
  ) {}

  /** No fresh CSMS heartbeat (> 2 min) → stored statuses are stale: all offline. */
  async live(rows: StationRow[]): Promise<StationRow[]> {
    if (await this.redis.exists(CSMS_ALIVE_KEY)) return rows;
    return rows.map((row) => ({ ...row, online: false }));
  }

  // ponytail: no bbox / q / connectorType / fast yet — one city, a few dozen
  // stations; filters come with search (spec stations-map, Н3 F).
  async list(partnerId?: string): Promise<StationSummary[]> {
    return (await this.live(await this.repo.list(partnerId))).map(summary);
  }

  /** For the realtime push after an OCPP event (by chargeBoxId). */
  async summaryByOcppId(ocppId: string): Promise<StationSummary | null> {
    const found = await this.repo.findByOcppId(ocppId);
    return found ? summary(((await this.live([found])) as [StationRow])[0]) : null;
  }

  async get(id: string): Promise<Station> {
    const found = await this.repo.find(id);
    if (!found) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    const [row] = (await this.live([found])) as [StationRow];
    return card(row);
  }
}

/** OpenAPI `Station` from a row (apply `live()` first). */
export function card(row: StationRow): Station {
  return {
    ...summary(row),
    photos: row.photos,
    connectors: row.connectors.map((c) => ({
      id: c.id,
      ocppConnectorId: c.ocppConnectorId,
      type: c.type,
      powerKw: c.powerKw,
      currentType: c.currentType,
      // A station without a link cannot report: its connectors are offline.
      status: row.online ? c.status : 'offline',
    })),
    tariff: {
      pricePerKwh: Number(row.pricePerKwh),
      ...(row.idleFeePerMinute === null ? {} : { idleFeePerMinute: Number(row.idleFeePerMinute) }),
    },
  };
}

export function summary(row: StationRow): StationSummary {
  return {
    id: row.id,
    number: `ZEUS #${row.number}`,
    name: row.name,
    ...(row.address === null ? {} : { address: row.address }),
    lat: row.lat,
    lon: row.lon,
    online: row.online,
    maxPowerKw: Math.max(0, ...row.connectors.map((c) => c.powerKw)),
    availableConnectors: row.online ? row.connectors.filter((c) => c.status === 'available').length : 0,
    totalConnectors: row.connectors.length,
  };
}
