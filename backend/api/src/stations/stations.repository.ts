import { Injectable } from '@nestjs/common';
import type { ConnectorStatus, Prisma } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

export const withConnectors = { connectors: { orderBy: { ocppConnectorId: 'asc' } } } satisfies Prisma.StationInclude;
export type StationRow = Prisma.StationGetPayload<{ include: typeof withConnectors }>;

@Injectable()
export class StationsRepository {
  constructor(private readonly prisma: PrismaService) {}

  /** `partnerId` set → only that partner's stations (rule 3, partner isolation). */
  list(partnerId?: string): Promise<StationRow[]> {
    return this.prisma.station.findMany({
      ...(partnerId ? { where: { partnerId } } : {}),
      include: withConnectors,
      orderBy: { number: 'asc' },
    });
  }

  find(id: string): Promise<StationRow | null> {
    return this.prisma.station.findUnique({ where: { id }, include: withConnectors });
  }

  findByOcppId(ocppId: string): Promise<StationRow | null> {
    return this.prisma.station.findUnique({ where: { ocppId }, include: withConnectors });
  }

  /**
   * By chargeBoxId; false when no such station. `offline_since` is set only on
   * the online → offline change, so a replayed disconnect keeps the first time.
   */
  async setOnline(ocppId: string, online: boolean): Promise<boolean> {
    const n = await this.prisma.$executeRaw`
      UPDATE stations SET
        offline_since = CASE WHEN ${online} THEN NULL WHEN online THEN now() ELSE COALESCE(offline_since, now()) END,
        online = ${online}
      WHERE ocpp_id = ${ocppId}`;
    return n > 0;
  }

  /** Partner stations (enabled) that went offline inside [from, to): candidates for the owner's push. */
  offlineBetween(from: Date, to: Date): Promise<{ id: string; partnerId: string; offlineSince: Date }[]> {
    return this.prisma.station.findMany({
      where: { online: false, enabled: true, partnerId: { not: null }, offlineSince: { gte: from, lt: to } },
      select: { id: true, partnerId: true, offlineSince: true },
    }) as Promise<{ id: string; partnerId: string; offlineSince: Date }[]>;
  }

  /** `status_at` moves only on a change: a repeated status keeps its age (`station_reset` waits on it). */
  async setConnectorStatus(ocppId: string, ocppConnectorId: number, status: ConnectorStatus): Promise<boolean> {
    const count = await this.prisma.$executeRaw`
      UPDATE connectors c SET
        status = ${status}::"ConnectorStatus",
        status_at = CASE WHEN c.status = ${status}::"ConnectorStatus" THEN c.status_at ELSE now() END
      FROM stations s
      WHERE s.id = c.station_id AND s.ocpp_id = ${ocppId} AND c.ocpp_connector_id = ${ocppConnectorId}`;
    return count > 0;
  }
}
