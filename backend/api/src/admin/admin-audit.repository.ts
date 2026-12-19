import { Injectable } from '@nestjs/common';
import type { AuditLog, Prisma, User } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

export const AUDIT_PAGE = 50;

export interface AuditFilter {
  /** Exact (`user.create`) or a whole group (`user`). */
  action: string | undefined;
  actorId: string | undefined;
  entityId: string | undefined;
  /** [from, before) */
  from: Date | undefined;
  before: Date | undefined;
}

@Injectable()
export class AdminAuditRepository {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Newest first, one row more than a page; cursor = id of the last row of the previous page.
   * ponytail: sorts without an index on created_at; add one if the log outgrows ~100k rows.
   */
  async page(f: AuditFilter, cursor?: string): Promise<AuditLog[]> {
    const and: Prisma.AuditLogWhereInput[] = [];
    if (f.action) and.push({ OR: [{ action: f.action }, { action: { startsWith: `${f.action}.` } }] });
    if (f.actorId) and.push({ actorId: f.actorId });
    if (f.entityId) and.push({ entityId: { in: [f.entityId, ...(await this.connectorsOf(f.entityId))] } });
    if (f.from) and.push({ createdAt: { gte: f.from } });
    if (f.before) and.push({ createdAt: { lt: f.before } });
    return this.prisma.auditLog.findMany({
      where: { AND: and },
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      take: AUDIT_PAGE + 1,
      ...(cursor ? { cursor: { id: cursor }, skip: 1 } : {}),
    });
  }

  async users(ids: string[]): Promise<Map<string, User>> {
    const rows = await this.prisma.user.findMany({ where: { id: { in: ids } } });
    return new Map(rows.map((u) => [u.id, u]));
  }

  /** By station id and by connector id (`connector.unlock` is logged on the connector). */
  async stationNumbers(ids: string[]): Promise<Map<string, number>> {
    const [stations, connectors] = await Promise.all([
      this.prisma.station.findMany({ where: { id: { in: ids } }, select: { id: true, number: true } }),
      this.prisma.connector.findMany({
        where: { id: { in: ids } },
        select: { id: true, station: { select: { number: true } } },
      }),
    ]);
    return new Map([
      ...stations.map((s) => [s.id, s.number] as const),
      ...connectors.map((c) => [c.id, c.station.number] as const),
    ]);
  }

  /** A station's log includes commands to its connectors. */
  private async connectorsOf(stationId: string): Promise<string[]> {
    const rows = await this.prisma.connector.findMany({ where: { stationId }, select: { id: true } });
    return rows.map((c) => c.id);
  }
}
