import { Injectable } from '@nestjs/common';
import type { Prisma, SessionRefund } from '@prisma/client';
import { recordAudit } from '../audit/audit';
import { PrismaService } from '../infra/infra.module';

export interface RefundRequest {
  sessionId: string;
  amount: bigint;
  reason: string;
  actorId: string;
  idempotencyKey: string;
}

export type RefundOutcome =
  | { ok: true; row: SessionRefund; refunded: bigint }
  | { ok: false; code: 'not_found' | 'session_not_refundable' | 'refund_exceeds_cost' };

/** Prisma for manual refunds; money only through the `post` callback (ADR-0007). */
@Injectable()
export class RefundsRepository {
  constructor(private readonly prisma: PrismaService) {}

  findByKey(idempotencyKey: string): Promise<SessionRefund | null> {
    return this.prisma.sessionRefund.findUnique({ where: { idempotencyKey } });
  }

  async refunded(sessionId: string): Promise<bigint> {
    return (await this.refundedOf([sessionId])).get(sessionId) ?? 0n;
  }

  /** Refunded so far per session; sessions without refunds are absent. */
  async refundedOf(sessionIds: string[]): Promise<Map<string, bigint>> {
    if (!sessionIds.length) return new Map();
    const rows = await this.prisma.sessionRefund.groupBy({
      by: ['sessionId'],
      where: { sessionId: { in: sessionIds } },
      _sum: { amount: true },
    });
    return new Map(rows.map((r) => [r.sessionId, r._sum.amount ?? 0n]));
  }

  /**
   * Under the session row lock, so two refunds never exceed the cost together:
   * the row, the ledger posting (`post`) and the audit commit at once. Throws
   * P2002 when a concurrent request with the same key won.
   */
  refund(
    req: RefundRequest,
    post: (tx: Prisma.TransactionClient, userId: string, refundId: string) => Promise<unknown>,
  ): Promise<RefundOutcome> {
    return this.prisma.$transaction(async (tx) => {
      const [session] = await tx.$queryRaw<{ userId: string | null; cost: bigint; settled: boolean }[]>`
        SELECT user_id AS "userId", cost, settled_at IS NOT NULL AS settled
        FROM charging_sessions WHERE id = ${req.sessionId}::uuid FOR UPDATE`;
      if (!session) return { ok: false, code: 'not_found' };
      if (!session.userId || !session.settled || session.cost <= 0n) {
        return { ok: false, code: 'session_not_refundable' };
      }
      const sum = await tx.sessionRefund.aggregate({ where: { sessionId: req.sessionId }, _sum: { amount: true } });
      const before = sum._sum.amount ?? 0n;
      if (before + req.amount > session.cost) return { ok: false, code: 'refund_exceeds_cost' };
      const row = await tx.sessionRefund.create({ data: req });
      await post(tx, session.userId, row.id);
      await recordAudit(tx, {
        actorId: req.actorId,
        action: 'refund.create',
        entityId: session.userId, // the journal names the client; the session is in `after`
        before: { sessionId: req.sessionId, refunded: Number(before) },
        after: {
          sessionId: req.sessionId,
          refunded: Number(before + req.amount),
          amount: Number(req.amount),
          reason: req.reason,
        },
      });
      return { ok: true, row, refunded: before + req.amount };
    });
  }
}
