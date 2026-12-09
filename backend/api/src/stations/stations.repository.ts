import { Injectable } from '@nestjs/common';
import type { ConnectorStatus, Prisma } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

const withConnectors = { connectors: { orderBy: { ocppConnectorId: 'asc' } } } satisfies Prisma.StationInclude;
export type StationRow = Prisma.StationGetPayload<{ include: typeof withConnectors }>;

@Injectable()
export class StationsRepository {
  constructor(private readonly prisma: PrismaService) {}

  list(): Promise<StationRow[]> {
    return this.prisma.station.findMany({ include: withConnectors, orderBy: { number: 'asc' } });
  }

  find(id: string): Promise<StationRow | null> {
    return this.prisma.station.findUnique({ where: { id }, include: withConnectors });
  }

  /** By chargeBoxId; false when no such station. */
  async setOnline(ocppId: string, online: boolean): Promise<boolean> {
    return (await this.prisma.station.updateMany({ where: { ocppId }, data: { online } })).count > 0;
  }

  async setConnectorStatus(ocppId: string, ocppConnectorId: number, status: ConnectorStatus): Promise<boolean> {
    const res = await this.prisma.connector.updateMany({
      where: { ocppConnectorId, station: { ocppId } },
      data: { status },
    });
    return res.count > 0;
  }
}
