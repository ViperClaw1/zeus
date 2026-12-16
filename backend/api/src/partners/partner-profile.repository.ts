import { Injectable } from '@nestjs/common';
import type { PartnerProfile, User } from '@prisma/client';
import { recordAudit } from '../audit/audit';
import { PrismaService } from '../infra/infra.module';

export type ProfileData = Omit<PartnerProfile, 'userId' | 'updatedBy' | 'updatedAt'>;
export type PartnerRow = User & { profile: PartnerProfile | null };

@Injectable()
export class PartnerProfileRepository {
  constructor(private readonly prisma: PrismaService) {}

  partner(id: string): Promise<PartnerRow | null> {
    return this.prisma.user.findFirst({ where: { id, role: 'partner' }, include: { profile: true } });
  }

  /** Station count and the distinct share rates, ascending. */
  async stations(partnerId: string): Promise<{ total: number; ratesBp: number[] }> {
    const rows = await this.prisma.station.findMany({ where: { partnerId }, select: { partnerRateBp: true } });
    const rates = new Set(rows.map((r) => r.partnerRateBp).filter((r): r is number => r !== null));
    return { total: rows.length, ratesBp: [...rates].sort((a, b) => a - b) };
  }

  /** Company name on the user, the rest on the profile, and the audit record — together. */
  save(partner: PartnerRow, actorId: string, name: string, data: ProfileData): Promise<void> {
    return this.prisma.$transaction(async (tx) => {
      await tx.user.update({ where: { id: partner.id }, data: { name } });
      const after = { ...data, updatedBy: actorId, updatedAt: new Date() };
      await tx.partnerProfile.upsert({
        where: { userId: partner.id },
        create: { userId: partner.id, ...after },
        update: after,
      });
      await recordAudit(tx, {
        actorId,
        action: 'partner.profile',
        entityId: partner.id,
        before: { name: partner.name, ...partner.profile },
        after: { name, ...data },
      });
    });
  }
}
