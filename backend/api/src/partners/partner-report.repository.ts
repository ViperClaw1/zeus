import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';
import { SESSION_MONEY } from '../sessions/session-revenue';

export interface ReportSession {
  settledAt: Date;
  number: number;
  energyWh: bigint;
  amount: bigint;
  /** A manual refund: negative amount, 0 kWh. */
  refund: boolean;
}

@Injectable()
export class PartnerReportRepository {
  constructor(private readonly prisma: PrismaService) {}

  /** `partnerId` null — any station (the admin's report). */
  async owns(partnerId: string | null, stationId: string): Promise<boolean> {
    return (await this.prisma.station.count({ where: { id: stationId, ...(partnerId ? { partnerId } : {}) } })) > 0;
  }

  /**
   * Sessions settled in [from, to) and refunds made in it (negative amount, 0 kWh): the rows the dashboard sums. Of the partner's stations,
   * or of all with `partnerId` null.
   */
  sessions(partnerId: string | null, from: Date, to: Date, stationId?: string): Promise<ReportSession[]> {
    const station = stationId ? Prisma.sql`AND st.id = ${stationId}::uuid` : Prisma.empty;
    const partner = partnerId ? Prisma.sql`AND st.partner_id = ${partnerId}::uuid` : Prisma.empty;
    return this.prisma.$queryRaw<ReportSession[]>`
      SELECT t.created_at AS "settledAt", st.number,
             (CASE WHEN t.kind = 'refund' THEN 0 ELSE s.energy_wh END)::bigint AS "energyWh", e.amount,
             t.kind = 'refund' AS refund
      FROM charging_sessions s
      JOIN stations st ON st.id = s.station_id ${partner} ${station}
      JOIN ledger_transactions t ON ${SESSION_MONEY}
      JOIN ledger_entries e ON e.transaction_id = t.id AND e.account = 'revenue'
      WHERE t.created_at >= ${from} AND t.created_at < ${to}
      ORDER BY t.created_at`;
  }
}
