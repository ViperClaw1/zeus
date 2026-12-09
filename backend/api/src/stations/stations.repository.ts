import { Injectable } from '@nestjs/common';
import type { Prisma } from '@prisma/client';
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
}
