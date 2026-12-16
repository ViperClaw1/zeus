import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

export interface ReportSession {
  settledAt: Date;
  number: number;
  energyWh: bigint;
  amount: bigint;
}

@Injectable()
export class PartnerReportRepository {
  constructor(private readonly prisma: PrismaService) {}

  async owns(partnerId: string, stationId: string): Promise<boolean> {
    return (await this.prisma.station.count({ where: { id: stationId, partnerId } })) > 0;
  }

  /** Sessions of the partner's stations settled in [from, to): the same rows the dashboard sums. */
  sessions(partnerId: string, from: Date, to: Date, stationId?: string): Promise<ReportSession[]> {
    const station = stationId ? Prisma.sql`AND st.id = ${stationId}::uuid` : Prisma.empty;
    return this.prisma.$queryRaw<ReportSession[]>`
      SELECT t.created_at AS "settledAt", st.number, s.energy_wh::bigint AS "energyWh", e.amount
      FROM charging_sessions s
      JOIN stations st ON st.id = s.station_id AND st.partner_id = ${partnerId}::uuid ${station}
      JOIN ledger_transactions t ON t.idempotency_key = 'session:' || s.id || ':settle'
      JOIN ledger_entries e ON e.transaction_id = t.id AND e.account = 'revenue'
      WHERE t.created_at >= ${from} AND t.created_at < ${to}
      ORDER BY t.created_at`;
  }
}
