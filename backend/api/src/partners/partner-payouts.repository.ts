import { Injectable } from '@nestjs/common';
import type { PartnerPayout, Prisma } from '@prisma/client';
import { recordAudit } from '../audit/audit';
import { PrismaService } from '../infra/infra.module';

@Injectable()
export class PartnerPayoutsRepository {
  constructor(private readonly prisma: PrismaService) {}

  async isPartner(id: string): Promise<boolean> {
    return (await this.prisma.user.count({ where: { id, role: 'partner' } })) > 0;
  }

  payoutsOf(partnerId: string): Promise<PartnerPayout[]> {
    return this.prisma.partnerPayout.findMany({
      where: { partnerId },
      orderBy: [{ paidOn: 'desc' }, { createdAt: 'desc' }],
    });
  }

  /**
   * Payout row + ledger posting + audit in one transaction. A repeated reference
   * throws P2002; a payout above the debt throws InsufficientFundsError from `post`.
   */
  record(
    partnerId: string,
    actorId: string,
    input: { amount: bigint; reference: string; paidOn: Date },
    post: (tx: Prisma.TransactionClient) => Promise<unknown>,
  ): Promise<PartnerPayout> {
    return this.prisma.$transaction(async (tx) => {
      const row = await tx.partnerPayout.create({ data: { partnerId, createdBy: actorId, ...input } });
      await post(tx);
      await recordAudit(tx, {
        actorId,
        action: 'payout.record',
        entityId: partnerId,
        after: {
          amount: String(input.amount),
          reference: input.reference,
          paidOn: row.paidOn.toISOString().slice(0, 10),
        },
      });
      return row;
    });
  }
}
