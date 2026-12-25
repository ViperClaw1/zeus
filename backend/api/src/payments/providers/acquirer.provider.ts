import { randomUUID } from 'node:crypto';
import { Injectable } from '@nestjs/common';
import type { CardBrand } from '@prisma/client';

/** Card the acquirer tokenized; we never see the number (spec wallet-payments). */
export interface CardToken {
  token: string;
  brand: CardBrand;
  last4: string;
  bankName: string | null;
}

export interface ChargeRequest {
  /** Our topup id: the acquirer's order id, so a retry of the same topup is one payment. */
  topupId: string;
  amount: bigint;
  /** Saved card token; without it the acquirer takes a new card on its page. */
  cardToken?: string;
  saveCard: boolean;
}

export type ChargeResult =
  | { status: 'succeeded'; providerRef: string; card?: CardToken }
  | { status: 'pending'; providerRef: string; redirectUrl: string }
  | { status: 'failed'; providerRef: string | null; failureCode: string };

/**
 * The only acquirer call (ADR-0018). The real one comes with the contract:
 * `pending` + 3DS page, the result later via POST /payments/acquirer/webhook.
 */
export abstract class AcquirerProvider {
  abstract readonly name: string;
  abstract charge(req: ChargeRequest): Promise<ChargeResult>;
  /** The payment's state at the acquirer, by our order id: reconciliation of a topup left `pending` (spec wallet-payments «Сверка»). */
  abstract status(req: Pick<ChargeRequest, 'topupId' | 'amount'>): Promise<ChargeResult>;
}

/**
 * dev/staging (PAYMENTS_ACQUIRER=fake) and tests: every payment succeeds at once,
 * a new card is saved as Visa •••• 4242. Amount 1 313 ₸ is declined — a fixed
 * trigger for the failure screens.
 */
@Injectable()
export class FakeAcquirer extends AcquirerProvider {
  readonly name = 'fake';
  static readonly DECLINED_AMOUNT = 131_300n;

  async charge(req: ChargeRequest): Promise<ChargeResult> {
    const providerRef = `fake-${req.topupId}`;
    if (req.amount === FakeAcquirer.DECLINED_AMOUNT) return { status: 'failed', providerRef, failureCode: 'declined' };
    const card: CardToken | undefined =
      !req.cardToken && req.saveCard
        ? { token: `fake-card-${randomUUID()}`, brand: 'visa', last4: '4242', bankName: null }
        : undefined;
    return { status: 'succeeded', providerRef, ...(card ? { card } : {}) };
  }

  /** Whatever charge() would have answered; a card is not saved on this path. */
  status(req: Pick<ChargeRequest, 'topupId' | 'amount'>): Promise<ChargeResult> {
    return this.charge({ ...req, saveCard: false });
  }
}
