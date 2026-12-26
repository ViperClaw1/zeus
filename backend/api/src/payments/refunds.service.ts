import { HttpStatus, Injectable } from '@nestjs/common';
import { Prisma, type SessionRefund } from '@prisma/client';
import { isUUID } from 'class-validator';
import { ProblemException } from '../common/problem';
import { LedgerService } from '../ledger/ledger.service';
import { refund as refundEntries } from '../ledger/postings';
import { RealtimeService } from '../realtime/realtime.service';
import { refundKey } from '../sessions/session-revenue';
import type { RefundInputDto } from './dto/refund-input.dto';
import { RefundsRepository } from './refunds.repository';

/** OpenAPI `Refund`. */
export interface Refund {
  id: string;
  sessionId: string;
  amount: number;
  refunded: number;
  createdAt: string;
}

const STATUS = {
  not_found: HttpStatus.NOT_FOUND,
  session_not_refundable: HttpStatus.CONFLICT,
  refund_exceeds_cost: HttpStatus.CONFLICT,
} as const;

/** Spec wallet-payments: manual refund of a session to the client's wallet. */
@Injectable()
export class RefundsService {
  constructor(
    private readonly repo: RefundsRepository,
    private readonly ledger: LedgerService,
    private readonly realtime: RealtimeService,
  ) {}

  async create(actorId: string, key: string | undefined, input: RefundInputDto): Promise<Refund> {
    const reason = input.reason.trim();
    if (!key || !isUUID(key) || !reason) throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const retried = await this.repo.findByKey(key);
    if (retried) return this.replay(retried, input);
    const req = { sessionId: input.sessionId, amount: BigInt(input.amount), reason, actorId, idempotencyKey: key };
    try {
      let client: string | undefined;
      const out = await this.repo.refund(req, (tx, userId, id) => {
        client = userId;
        return this.ledger.post(
          { idempotencyKey: refundKey(id), kind: 'refund', entries: refundEntries(userId, req.amount) },
          tx,
        );
      });
      if (!out.ok) throw new ProblemException(STATUS[out.code], out.code);
      if (client) this.realtime.walletChanged(client);
      return toApi(out.row, out.refunded);
    } catch (e) {
      if (!(e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002')) throw e;
      return this.replay((await this.repo.findByKey(key))!, input); // a concurrent retry won
    }
  }

  /** Refunded so far per session, for the admin's history of a client. */
  refundedOf(sessionIds: string[]): Promise<Map<string, bigint>> {
    return this.repo.refundedOf(sessionIds);
  }

  /** The same key again: the first refund, if the request is the same. */
  private async replay(row: SessionRefund, input: RefundInputDto): Promise<Refund> {
    if (row.sessionId !== input.sessionId || row.amount !== BigInt(input.amount)) {
      throw new ProblemException(HttpStatus.CONFLICT, 'idempotency_conflict');
    }
    return toApi(row, await this.repo.refunded(row.sessionId));
  }
}

function toApi(row: SessionRefund, refunded: bigint): Refund {
  return {
    id: row.id,
    sessionId: row.sessionId,
    amount: Number(row.amount),
    refunded: Number(refunded),
    createdAt: row.createdAt.toISOString(),
  };
}
