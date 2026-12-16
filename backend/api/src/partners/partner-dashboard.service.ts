import { Injectable } from '@nestjs/common';
import { LedgerService } from '../ledger/ledger.service';
import { account } from '../ledger/postings';
import { monthKey, periodStart } from './month';
import { PartnerDashboardRepository } from './partner-dashboard.repository';

export type Period = 'day' | 'week' | 'month';

/** OpenAPI `PartnerDashboard`. Money is tiyn as a JSON integer (exact below 2^53). */
export interface PartnerDashboard {
  from: string;
  revenue: number;
  sessions: number;
  energyWh: number;
  closedMonth: string | null;
  partnerShare: number;
  owed: number;
  stationsOnline: number;
  stationsTotal: number;
}

/**
 * Spec partner-mode: the partner's home. Period numbers are preliminary; the share
 * exists only for closed months, so it is the latest closed month's.
 */
@Injectable()
export class PartnerDashboardService {
  constructor(
    private readonly repo: PartnerDashboardRepository,
    private readonly ledger: LedgerService,
  ) {}

  async get(partnerId: string, period: Period, now = new Date()): Promise<PartnerDashboard> {
    const from = periodStart(period, now);
    const [stats, last, owed, stations] = await Promise.all([
      this.repo.period(partnerId, from),
      this.repo.lastShare(partnerId),
      this.ledger.balance(account.partnerPayable(partnerId)),
      this.repo.stations(partnerId),
    ]);
    return {
      from: from.toISOString(),
      revenue: Number(stats.revenue),
      sessions: stats.sessions,
      energyWh: Number(stats.energyWh),
      closedMonth: last ? monthKey(last.month) : null,
      partnerShare: Number(last?.share ?? 0n),
      owed: Number(owed),
      stationsOnline: stations.online,
      stationsTotal: stations.total,
    };
  }
}
