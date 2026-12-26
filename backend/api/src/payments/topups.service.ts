import { HttpStatus, Inject, Injectable } from '@nestjs/common';
import { Prisma, type SavedCard as CardRow, type Topup as Row } from '@prisma/client';
import { isUUID } from 'class-validator';
import { ProblemException } from '../common/problem';
import { LedgerService } from '../ledger/ledger.service';
import { topup as topupEntries } from '../ledger/postings';
import { RealtimeService } from '../realtime/realtime.service';
import { TOPUP_MAX, TOPUP_MIN, type TopupInputDto } from './dto/topup-input.dto';
import { AcquirerProvider, type ChargeResult } from './providers/acquirer.provider';
import { TopupsRepository } from './topups.repository';

/** OpenAPI `Topup`. */
export interface Topup {
  topupId: string;
  status: 'pending' | 'succeeded' | 'failed';
  amount: number;
  createdAt: string;
  redirectUrl?: string;
  failureCode?: string;
}

/** OpenAPI `SavedCard`. */
export interface SavedCard {
  id: string;
  brand: CardRow['brand'];
  last4: string;
  bankName: string | null;
}

/** Ledger key of a card top-up (ADR-0007): the history shows it as `method: card`. */
export const topupKey = (topupId: string): string => `acq:${topupId}`;

/** Spec wallet-payments: card top-ups through the acquirer (ADR-0018), money via the ledger. */
@Injectable()
export class TopupsService {
  constructor(
    private readonly repo: TopupsRepository,
    private readonly ledger: LedgerService,
    private readonly realtime: RealtimeService,
    /** null: no acquirer configured — top-ups answer 503. */
    @Inject(AcquirerProvider) private readonly acquirer: AcquirerProvider | null,
  ) {}

  async create(userId: string, key: string | undefined, input: TopupInputDto): Promise<Topup> {
    if (!key || !isUUID(key)) throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const saveCard = !input.savedCardId && (input.saveCard ?? false);
    const retried = await this.repo.findByKey(userId, key);
    if (retried) return toApi(sameRequest(retried, input, saveCard));
    const [acquirer, card] = await this.checkable(userId, input);
    const data = {
      userId,
      idempotencyKey: key,
      amount: BigInt(input.amount),
      savedCardId: card?.id ?? null,
      saveCard,
      provider: acquirer.name,
    };
    const opened = await this.open(data);
    if (!opened) return toApi(sameRequest(await this.mustFind(userId, key), input, saveCard)); // a concurrent retry won
    // Outside the DB transaction: a network call. If it throws, the row stays
    // `pending` and the daily reconciliation with the acquirer settles it (Н8).
    const outcome = await acquirer.charge({
      topupId: opened.id,
      amount: opened.amount,
      ...(card ? { cardToken: card.token } : {}),
      saveCard,
    });
    return toApi(await this.settle(opened, outcome));
  }

  /** The acquirer's outcome → the row; `succeeded` posts the money once (also from reconciliation). */
  async settle(row: Row, outcome: ChargeResult): Promise<Row> {
    const done = await this.repo.complete(row, outcome, (tx) => {
      // The user was deleted meanwhile: nobody to credit, the row stays `pending` in the reconciliation report.
      if (!row.userId) throw new Error(`topup ${row.id} has no user`);
      const entries = topupEntries(row.userId, row.amount, 'acquirer');
      return this.ledger.post({ idempotencyKey: topupKey(row.id), kind: 'topup', entries }, tx);
    });
    if (done.status === 'succeeded' && done.userId) this.realtime.walletChanged(done.userId);
    return done;
  }

  /** Range, own card, configured acquirer — before any row is written. */
  private async checkable(userId: string, input: TopupInputDto): Promise<[AcquirerProvider, CardRow | null]> {
    if (input.amount < TOPUP_MIN || input.amount > TOPUP_MAX)
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'amount_out_of_range');
    const card = input.savedCardId ? await this.repo.findCard(userId, input.savedCardId) : null;
    if (input.savedCardId && !card) throw new ProblemException(HttpStatus.NOT_FOUND, 'card_not_found');
    if (!this.acquirer) throw new ProblemException(HttpStatus.SERVICE_UNAVAILABLE, 'payments_unavailable');
    return [this.acquirer, card];
  }

  /** null: the unique (user, key) index says a concurrent request created it first. */
  private async open(data: Prisma.TopupUncheckedCreateInput): Promise<Row | null> {
    try {
      return await this.repo.create(data);
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') return null;
      throw e;
    }
  }

  private async mustFind(userId: string, key: string): Promise<Row> {
    const row = await this.repo.findByKey(userId, key);
    if (!row) throw new Error(`topup ${key} vanished after a unique conflict`);
    return row;
  }

  async get(userId: string, id: string): Promise<Topup> {
    const row = await this.repo.findOwn(userId, id);
    if (!row) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return toApi(row);
  }

  async cards(userId: string): Promise<SavedCard[]> {
    return (await this.repo.cards(userId)).map((c) => ({
      id: c.id,
      brand: c.brand,
      last4: c.last4,
      bankName: c.bankName,
    }));
  }

  async deleteCard(userId: string, id: string): Promise<void> {
    if (!(await this.repo.deleteCard(userId, id))) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
  }
}

/** A retry must repeat the request: the same key with another body is a client bug. */
function sameRequest(row: Row, input: TopupInputDto, saveCard: boolean): Row {
  const same =
    row.amount === BigInt(input.amount) &&
    row.saveCard === saveCard &&
    (row.savedCardId ?? null) === (input.savedCardId ?? null);
  if (!same) throw new ProblemException(HttpStatus.CONFLICT, 'idempotency_conflict');
  return row;
}

function toApi(r: Row): Topup {
  return {
    topupId: r.id,
    status: r.status,
    amount: Number(r.amount),
    createdAt: r.createdAt.toISOString(),
    ...(r.status === 'pending' && r.redirectUrl ? { redirectUrl: r.redirectUrl } : {}),
    ...(r.failureCode ? { failureCode: r.failureCode } : {}),
  };
}
