import { Injectable } from '@nestjs/common';
import type { Prisma, SavedCard, Topup } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';
import type { ChargeResult } from './providers/acquirer.provider';

/** Prisma for top-ups and saved cards; money only through the `post` callback (ADR-0007). */
@Injectable()
export class TopupsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findByKey(userId: string, idempotencyKey: string): Promise<Topup | null> {
    return this.prisma.topup.findUnique({ where: { userId_idempotencyKey: { userId, idempotencyKey } } });
  }

  findOwn(userId: string, id: string): Promise<Topup | null> {
    return this.prisma.topup.findFirst({ where: { id, userId } });
  }

  /** Throws P2002 when a concurrent request with the same key won. */
  create(data: Prisma.TopupUncheckedCreateInput): Promise<Topup> {
    return this.prisma.topup.create({ data });
  }

  /**
   * Pending row → its outcome. `succeeded` posts the money (via `post`), saves a
   * new card and flips the status in one transaction; the `status: pending`
   * guard makes a second outcome (webhook after the answer) a no-op.
   */
  complete(
    topup: Topup,
    outcome: ChargeResult,
    post: (tx: Prisma.TransactionClient) => Promise<unknown>,
  ): Promise<Topup> {
    return this.prisma.$transaction(async (tx) => {
      const done = outcome.status !== 'pending';
      const { count } = await tx.topup.updateMany({
        where: { id: topup.id, status: 'pending' },
        data: {
          status: outcome.status,
          providerRef: outcome.providerRef,
          redirectUrl: outcome.status === 'pending' ? outcome.redirectUrl : null,
          failureCode: outcome.status === 'failed' ? outcome.failureCode : null,
          completedAt: done ? new Date() : null,
        },
      });
      if (count && outcome.status === 'succeeded') {
        await post(tx);
        if (outcome.card && topup.userId) {
          await tx.savedCard.create({ data: { userId: topup.userId, provider: topup.provider, ...outcome.card } });
        }
      }
      return tx.topup.findUniqueOrThrow({ where: { id: topup.id } });
    });
  }

  findCard(userId: string, id: string): Promise<SavedCard | null> {
    return this.prisma.savedCard.findFirst({ where: { id, userId } });
  }

  cards(userId: string): Promise<SavedCard[]> {
    return this.prisma.savedCard.findMany({ where: { userId }, orderBy: [{ createdAt: 'desc' }, { id: 'desc' }] });
  }

  /** Topups keep their history: `saved_card_id` becomes NULL (FK ON DELETE SET NULL). */
  async deleteCard(userId: string, id: string): Promise<boolean> {
    return (await this.prisma.savedCard.deleteMany({ where: { id, userId } })).count > 0;
  }
}
