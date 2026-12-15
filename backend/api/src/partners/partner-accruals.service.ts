import { HttpStatus, Injectable } from '@nestjs/common';
import type { StationOpex } from '@prisma/client';
import { ProblemException } from '../common/problem';
import { LedgerService } from '../ledger/ledger.service';
import { partnerShare } from '../ledger/postings';
import { monthKey, parseMonth, shareOf, type Month } from './month';
import { PartnerAccrualsRepository, type AccrualRow, type StationRef } from './partner-accruals.repository';

/** OpenAPI `StationMonth`. Money is tiyn as a JSON integer (exact below 2^53). */
export interface StationMonth {
  stationId: string;
  number: string;
  month: string;
  revenue: number;
  opex: { id: string; item: string; amount: number; createdAt: string }[];
  opexTotal: number;
  shareBase: number;
  partnerRateBp: number | null;
  partnerShare: number;
  closed: boolean;
  closedAt: string | null;
}

/**
 * Sessions settle when they end; one still settling at midnight commits a moment
 * later. Closing waits this long after the month so its revenue is complete.
 */
const CLOSE_GRACE_MS = 10 * 60_000;

const sum = (opex: StationOpex[]) => opex.reduce((s, o) => s + o.amount, 0n);

/** Spec partner-mode «Расчёт выплат партнёру»: opex by item, month close → share. */
@Injectable()
export class PartnerAccrualsService {
  constructor(
    private readonly repo: PartnerAccrualsRepository,
    private readonly ledger: LedgerService,
  ) {}

  async get(stationId: string, key: string): Promise<StationMonth> {
    const [station, month] = await this.target(stationId, key);
    const [accrual, opex] = await Promise.all([this.repo.accrual(stationId, month), this.repo.opex(stationId, month)]);
    if (accrual) return view({ ...accrual, station }, opex);
    const revenue = await this.repo.revenue(stationId, month);
    const { base, share } = shareOf(revenue, sum(opex), station.partnerRateBp);
    return {
      ...head(station, month.key),
      revenue: Number(revenue),
      opex: opex.map(item),
      opexTotal: Number(sum(opex)),
      shareBase: Number(base),
      partnerRateBp: station.partnerRateBp,
      partnerShare: Number(share),
      closed: false,
      closedAt: null,
    };
  }

  async addOpex(actorId: string, stationId: string, key: string, input: { item: string; amount: number }) {
    const [, month] = await this.target(stationId, key);
    const done = await this.repo.changeOpex(stationId, month, actorId, async (tx) => {
      const row = await tx.stationOpex.create({
        data: { stationId, month: month.date, item: input.item, amount: BigInt(input.amount), createdBy: actorId },
      });
      return { action: 'opex.add', entityId: stationId, after: { month: key, item: row.item, amount: input.amount } };
    });
    if (done === false) throw new ProblemException(HttpStatus.CONFLICT, 'month_closed');
    return this.get(stationId, key);
  }

  async deleteOpex(actorId: string, stationId: string, key: string, opexId: string) {
    const [, month] = await this.target(stationId, key);
    const done = await this.repo.changeOpex(stationId, month, actorId, async (tx) => {
      const row = await tx.stationOpex.findFirst({ where: { id: opexId, stationId, month: month.date } });
      if (!row) return null;
      await tx.stationOpex.delete({ where: { id: opexId } });
      const before = { month: key, item: row.item, amount: Number(row.amount) };
      return { action: 'opex.delete', entityId: stationId, before };
    });
    if (done === false) throw new ProblemException(HttpStatus.CONFLICT, 'month_closed');
    if (done === null) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return this.get(stationId, key);
  }

  async close(actorId: string, stationId: string, key: string, now = new Date()): Promise<StationMonth> {
    const [station, month] = await this.target(stationId, key);
    const { partnerId, partnerRateBp } = station;
    if (!partnerId || partnerRateBp === null) throw new ProblemException(HttpStatus.BAD_REQUEST, 'not_partner_station');
    if (now.getTime() < month.to.getTime() + CLOSE_GRACE_MS) {
      throw new ProblemException(HttpStatus.CONFLICT, 'month_not_over');
    }
    const closed = await this.repo.close(
      { ...station, partnerId, partnerRateBp },
      month,
      actorId,
      async (tx) => {
        const [revenue, opex] = await Promise.all([
          this.repo.revenue(stationId, month, tx),
          tx.stationOpex.findMany({ where: { stationId, month: month.date } }),
        ]);
        return { revenue, opex: sum(opex), share: shareOf(revenue, sum(opex), partnerRateBp).share };
      },
      (tx, share) =>
        this.ledger.post(
          {
            idempotencyKey: `partner:${stationId}:${month.key}:share`,
            kind: 'partner_share',
            entries: partnerShare(partnerId, share),
          },
          tx,
        ),
    );
    if (!closed) throw new ProblemException(HttpStatus.CONFLICT, 'month_closed');
    return this.get(stationId, key);
  }

  /** Closed months of the partner's stations, newest first (the partner id comes from the JWT). */
  async listForPartner(partnerId: string): Promise<StationMonth[]> {
    const rows = await this.repo.accrualsOf(partnerId);
    const opex = await this.repo.opexOf(rows.map((r) => ({ stationId: r.stationId, month: r.month })));
    return rows.map((r) =>
      view(
        r,
        opex.filter((o) => o.stationId === r.stationId && o.month.getTime() === r.month.getTime()),
      ),
    );
  }

  private async target(stationId: string, key: string): Promise<[StationRef, Month]> {
    const month = parseMonth(key);
    if (!month) throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const station = await this.repo.station(stationId);
    if (!station) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return [station, month];
  }
}

const head = (s: { id: string; number: number }, month: string) => ({
  stationId: s.id,
  number: `ZEUS #${s.number}`,
  month,
});

const item = (o: StationOpex) => ({
  id: o.id,
  item: o.item,
  amount: Number(o.amount),
  createdAt: o.createdAt.toISOString(),
});

/** A closed month: the numbers fixed at closing. */
function view(a: AccrualRow, opex: StationOpex[]): StationMonth {
  return {
    ...head({ id: a.stationId, number: a.station.number }, monthKey(a.month)),
    revenue: Number(a.revenue),
    opex: opex.map(item),
    opexTotal: Number(a.opex),
    shareBase: Number(a.revenue - a.opex),
    partnerRateBp: a.rateBp,
    partnerShare: Number(a.share),
    closed: true,
    closedAt: a.closedAt.toISOString(),
  };
}
