import { HttpStatus, Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { ProblemException } from '../common/problem';
import { InsufficientFundsError, LedgerService } from '../ledger/ledger.service';
import { account, partnerPayout } from '../ledger/postings';
import { PartnerPayoutsRepository } from './partner-payouts.repository';

/** OpenAPI `PartnerPayouts`. Money is tiyn as a JSON integer (exact below 2^53). */
export interface PartnerPayouts {
  owed: number;
  items: { id: string; amount: number; reference: string; paidOn: string; createdAt: string }[];
}

/** Spec partner-mode: accounting pays the partner by hand, the admin records the transfer. */
@Injectable()
export class PartnerPayoutsService {
  constructor(
    private readonly repo: PartnerPayoutsRepository,
    private readonly ledger: LedgerService,
  ) {}

  /** The partner id comes from the JWT (partner route) or is checked to be a partner (admin route). */
  async list(partnerId: string): Promise<PartnerPayouts> {
    const [owed, rows] = await Promise.all([
      this.ledger.balance(account.partnerPayable(partnerId)),
      this.repo.payoutsOf(partnerId),
    ]);
    return {
      owed: Number(owed),
      items: rows.map((r) => ({
        id: r.id,
        amount: Number(r.amount),
        reference: r.reference,
        paidOn: r.paidOn.toISOString().slice(0, 10),
        createdAt: r.createdAt.toISOString(),
      })),
    };
  }

  async listForAdmin(partnerId: string): Promise<PartnerPayouts> {
    await this.assertPartner(partnerId);
    return this.list(partnerId);
  }

  async record(
    actorId: string,
    partnerId: string,
    input: { amount: number; reference: string; paidOn: string },
  ): Promise<PartnerPayouts> {
    await this.assertPartner(partnerId);
    const amount = BigInt(input.amount);
    try {
      await this.repo.record(partnerId, actorId, { ...input, amount, paidOn: new Date(input.paidOn) }, (tx) =>
        this.ledger.post(
          {
            idempotencyKey: `partner:${partnerId}:payout:${input.reference}`,
            kind: 'partner_payout',
            entries: partnerPayout(partnerId, amount),
          },
          tx,
        ),
      );
    } catch (e) {
      if (e instanceof InsufficientFundsError) throw new ProblemException(HttpStatus.CONFLICT, 'payout_exceeds_owed');
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') {
        throw new ProblemException(HttpStatus.CONFLICT, 'payout_duplicate');
      }
      throw e;
    }
    return this.list(partnerId);
  }

  private async assertPartner(id: string): Promise<void> {
    if (!(await this.repo.isPartner(id))) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
  }
}
