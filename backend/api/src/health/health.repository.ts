import { Injectable } from '@nestjs/common';
import { PrismaService } from '../infra/infra.module';

@Injectable()
export class HealthRepository {
  constructor(private readonly prisma: PrismaService) {}

  async ping(): Promise<void> {
    await this.prisma.$queryRaw`SELECT 1`;
  }

  stations(): Promise<{ number: number; online: boolean; enabled: boolean; offlineSince: Date | null }[]> {
    return this.prisma.station.findMany({ select: { number: true, online: true, enabled: true, offlineSince: true } });
  }

  activeSessions(): Promise<number> {
    return this.prisma.chargingSession.count({ where: { status: { notIn: ['completed', 'failed'] } } });
  }

  /** Paid sessions without a fiscal receipt: still being tried, and given up after MAX_ATTEMPTS. */
  async receipts(maxAttempts: number): Promise<{ pending: number; stuck: number }> {
    const [r] = await this.prisma.$queryRaw<{ pending: number; stuck: number }[]>`
      SELECT count(*) FILTER (WHERE receipt_attempts < ${maxAttempts})::int AS pending,
             count(*) FILTER (WHERE receipt_attempts >= ${maxAttempts})::int AS stuck
      FROM charging_sessions WHERE settled_at IS NOT NULL AND cost > 0 AND receipt_url IS NULL`;
    return r ?? { pending: 0, stuck: 0 };
  }

  /** Sum of every ledger entry: 0 unless the double entry is broken (ADR-0007). */
  // ponytail: full scan per scrape; a running total if ledger_entries reaches millions of rows.
  async ledgerSum(): Promise<bigint> {
    const r = await this.prisma.ledgerEntry.aggregate({ _sum: { amount: true } });
    return r._sum.amount ?? 0n;
  }
}
