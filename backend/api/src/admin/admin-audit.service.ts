import { Injectable } from '@nestjs/common';
import type { AuditLog, Prisma, Role } from '@prisma/client';
import { AdminAuditRepository, AUDIT_PAGE, type AuditFilter } from './admin-audit.repository';

/** OpenAPI `AuditRecord`. */
export interface AuditRecord {
  id: string;
  createdAt: string;
  action: string;
  actorId: string;
  actor: { phone: string; name: string | null; role: Role } | null;
  entityId: string;
  entityName: string | null;
  before: Prisma.JsonValue;
  after: Prisma.JsonValue;
}

export interface AuditPage {
  items: AuditRecord[];
  nextCursor: string | null;
}

/** Spec admin-panel «Журнал аудита»: names are today's; a deleted user or station leaves only its id. */
@Injectable()
export class AdminAuditService {
  constructor(private readonly repo: AdminAuditRepository) {}

  async list(filter: AuditFilter, cursor?: string): Promise<AuditPage> {
    const rows = await this.repo.page(filter, cursor);
    const page = rows.slice(0, AUDIT_PAGE);
    const [users, stations] = await Promise.all([
      this.repo.users(page.flatMap((r) => [r.actorId, r.entityId])),
      this.repo.stationNumbers(page.map((r) => r.entityId)),
    ]);
    const entityName = (r: AuditLog) => {
      const number = stations.get(r.entityId);
      if (number !== undefined) return `ZEUS #${number}`;
      const user = users.get(r.entityId);
      return user ? (user.name ?? user.phone) : null;
    };
    return {
      items: page.map((r) => {
        const actor = users.get(r.actorId);
        return {
          id: r.id,
          createdAt: r.createdAt.toISOString(),
          action: r.action,
          actorId: r.actorId,
          actor: actor ? { phone: actor.phone, name: actor.name, role: actor.role } : null,
          entityId: r.entityId,
          entityName: entityName(r),
          before: r.before,
          after: r.after,
        };
      }),
      nextCursor: rows.length > AUDIT_PAGE ? (page.at(-1)?.id ?? null) : null,
    };
  }
}
