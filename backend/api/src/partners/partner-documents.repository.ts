import { Injectable } from '@nestjs/common';
import type { PartnerDocument } from '@prisma/client';
import { recordAudit } from '../audit/audit';
import { PrismaService } from '../infra/infra.module';

@Injectable()
export class PartnerDocumentsRepository {
  constructor(private readonly prisma: PrismaService) {}

  async isPartner(id: string): Promise<boolean> {
    return (await this.prisma.user.count({ where: { id, role: 'partner' } })) > 0;
  }

  list(partnerId: string): Promise<PartnerDocument[]> {
    return this.prisma.partnerDocument.findMany({ where: { partnerId }, orderBy: { createdAt: 'desc' } });
  }

  /** Only the partner's own: a foreign id finds nothing. */
  find(partnerId: string, id: string): Promise<PartnerDocument | null> {
    return this.prisma.partnerDocument.findFirst({ where: { id, partnerId } });
  }

  add(
    actorId: string,
    data: { partnerId: string; title: string; objectKey: string; sizeBytes: number },
  ): Promise<PartnerDocument> {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.partnerDocument.create({ data: { ...data, createdBy: actorId } });
      await recordAudit(tx, {
        actorId,
        action: 'document.add',
        entityId: data.partnerId,
        after: { id: row.id, title: row.title, sizeBytes: row.sizeBytes },
      });
      return row;
    });
  }

  remove(actorId: string, doc: PartnerDocument): Promise<void> {
    return this.prisma.$transaction(async (tx) => {
      await tx.partnerDocument.delete({ where: { id: doc.id } });
      await recordAudit(tx, {
        actorId,
        action: 'document.delete',
        entityId: doc.partnerId,
        before: { id: doc.id, title: doc.title, sizeBytes: doc.sizeBytes },
      });
    });
  }
}
