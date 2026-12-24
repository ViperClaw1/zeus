import { Injectable } from '@nestjs/common';
import { PrismaService } from '../infra/infra.module';
import { SESSION_MONEY } from '../sessions/session-revenue';

@Injectable()
export class PartnerDashboardRepository {
  constructor(private readonly prisma: PrismaService) {}

  async isPartner(id: string): Promise<boolean> {
    return (await this.prisma.user.count({ where: { id, role: 'partner' } })) > 0;
  }

  /**
   * Sessions of the partner's stations settled since `from`: their `revenue` entries
   * (settlements and refunds, as month close counts them), count and energy of settlements.
   * A session that charged 0 has no revenue entry and is not counted.
   */
  async period(partnerId: string, from: Date): Promise<{ revenue: bigint; sessions: number; energyWh: bigint }> {
    const [row] = await this.prisma.$queryRaw<{ revenue: bigint; sessions: number; energyWh: bigint }[]>`
      SELECT COALESCE(SUM(e.amount), 0)::bigint AS revenue,
             (COUNT(*) FILTER (WHERE t.kind <> 'refund'))::int AS sessions,
             COALESCE(SUM(s.energy_wh) FILTER (WHERE t.kind <> 'refund'), 0)::bigint AS "energyWh"
      FROM charging_sessions s
      JOIN stations st ON st.id = s.station_id AND st.partner_id = ${partnerId}::uuid
      JOIN ledger_transactions t ON ${SESSION_MONEY}
      JOIN ledger_entries e ON e.transaction_id = t.id AND e.account = 'revenue'
      WHERE t.created_at >= ${from}`;
    return row ?? { revenue: 0n, sessions: 0, energyWh: 0n };
  }

  /** The partner's latest closed month and the share over all its stations. */
  async lastShare(partnerId: string): Promise<{ month: Date; share: bigint } | null> {
    const last = await this.prisma.partnerAccrual.findFirst({
      where: { partnerId },
      orderBy: { month: 'desc' },
      select: { month: true },
    });
    if (!last) return null;
    const sum = await this.prisma.partnerAccrual.aggregate({
      where: { partnerId, month: last.month },
      _sum: { share: true },
    });
    return { month: last.month, share: sum._sum.share ?? 0n };
  }

  async stations(partnerId: string): Promise<{ online: number; total: number }> {
    const [online, total] = await Promise.all([
      this.prisma.station.count({ where: { partnerId, online: true } }),
      this.prisma.station.count({ where: { partnerId } }),
    ]);
    return { online, total };
  }
}
