import { Injectable } from '@nestjs/common';
import { Prisma, type KaspiPayment } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

/** Prisma for Kaspi payments; money only through the `post` callback (ADR-0007). */
@Injectable()
export class KaspiRepository {
  constructor(private readonly prisma: PrismaService) {}

  findByTxn(txnId: string): Promise<KaspiPayment | null> {
    return this.prisma.kaspiPayment.findUnique({ where: { txnId } });
  }

  /** A client account Kaspi may top up: not blocked (blocked clients cannot spend it). */
  async findClient(phone: string): Promise<string | null> {
    const user = await this.prisma.user.findFirst({ where: { phone, role: 'client', blockedAt: null } });
    return user?.id ?? null;
  }

  /**
   * The row and its posting in one transaction. null: a concurrent `pay` with
   * the same `txn_id` won (unique index) — the caller answers from its row.
   */
  async create(
    data: Prisma.KaspiPaymentUncheckedCreateInput,
    post: (tx: Prisma.TransactionClient) => Promise<unknown>,
  ): Promise<KaspiPayment | null> {
    try {
      return await this.prisma.$transaction(async (tx) => {
        const row = await tx.kaspiPayment.create({ data });
        await post(tx);
        return row;
      });
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') return null;
      throw e;
    }
  }
}
