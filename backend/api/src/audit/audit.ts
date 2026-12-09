import type { Prisma } from '@prisma/client';

export interface AuditEntry {
  actorId: string;
  action: string;
  entityId: string;
  before?: unknown;
  after?: unknown;
}

/**
 * Spec admin-panel: every admin mutation is logged with before/after. Call it
 * inside the mutation's transaction so the change and its record commit together.
 */
export async function recordAudit(tx: Prisma.TransactionClient, e: AuditEntry): Promise<void> {
  await tx.auditLog.create({
    data: {
      actorId: e.actorId,
      action: e.action,
      entityId: e.entityId,
      ...(e.before === undefined ? {} : { before: e.before as Prisma.InputJsonValue }),
      ...(e.after === undefined ? {} : { after: e.after as Prisma.InputJsonValue }),
    },
  });
}
