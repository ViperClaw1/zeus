import { Injectable } from '@nestjs/common';
import type { PartnerAccrual, Prisma, StationOpex } from '@prisma/client';
import { recordAudit } from '../audit/audit';
import { PrismaService } from '../infra/infra.module';
import type { Month } from './month';

export interface StationRef {
  id: string;
  number: number;
  partnerId: string | null;
  partnerRateBp: number | null;
}

export type AccrualRow = PartnerAccrual & { station: { number: number } };

const stationRef = { id: true, number: true, partnerId: true, partnerRateBp: true } as const;

@Injectable()
export class PartnerAccrualsRepository {
  constructor(private readonly prisma: PrismaService) {}

  station(id: string): Promise<StationRef | null> {
    return this.prisma.station.findUnique({ where: { id }, select: stationRef });
  }

  /**
   * Revenue of the station's sessions settled within the month: their `revenue` entries
   * (key `session:<id>:settle`, spec partner-mode «Выручка»).
   * ponytail: manual refunds (Н7) must post against `revenue` with a session key too — extend the key match then.
   */
  async revenue(stationId: string, month: Month, tx: Prisma.TransactionClient = this.prisma): Promise<bigint> {
    const [row] = await tx.$queryRaw<{ sum: bigint }[]>`
      SELECT COALESCE(SUM(e.amount), 0)::bigint AS sum
      FROM charging_sessions s
      JOIN ledger_transactions t ON t.idempotency_key = 'session:' || s.id || ':settle'
      JOIN ledger_entries e ON e.transaction_id = t.id AND e.account = 'revenue'
      WHERE s.station_id = ${stationId}::uuid AND t.created_at >= ${month.from} AND t.created_at < ${month.to}`;
    return row?.sum ?? 0n;
  }

  opex(stationId: string, month: Month): Promise<StationOpex[]> {
    return this.prisma.stationOpex.findMany({
      where: { stationId, month: month.date },
      orderBy: { createdAt: 'asc' },
    });
  }

  accrual(stationId: string, month: Month): Promise<PartnerAccrual | null> {
    return this.prisma.partnerAccrual.findUnique({ where: { stationId_month: { stationId, month: month.date } } });
  }

  /** `partnerId` null — of all partners. */
  accrualsOf(partnerId: string | null): Promise<AccrualRow[]> {
    return this.prisma.partnerAccrual.findMany({
      where: partnerId ? { partnerId } : {},
      include: { station: { select: { number: true } } },
      orderBy: [{ month: 'desc' }, { stationId: 'asc' }],
    });
  }

  opexOf(keys: { stationId: string; month: Date }[]): Promise<StationOpex[]> {
    if (!keys.length) return Promise.resolve([]);
    return this.prisma.stationOpex.findMany({ where: { OR: keys }, orderBy: { createdAt: 'asc' } });
  }

  /**
   * Opex change under the station row lock: a concurrent close either sees it or makes it fail.
   * Returns false when the month is already closed.
   */
  changeOpex(
    stationId: string,
    month: Month,
    actorId: string,
    change: (
      tx: Prisma.TransactionClient,
    ) => Promise<{ action: string; entityId: string; before?: unknown; after?: unknown } | null>,
  ): Promise<boolean | null> {
    return this.prisma.$transaction(async (tx) => {
      await this.lock(tx, stationId);
      if (await tx.partnerAccrual.count({ where: { stationId, month: month.date } })) return false;
      const audit = await change(tx);
      if (!audit) return null;
      await recordAudit(tx, { actorId, ...audit });
      return true;
    });
  }

  /**
   * Accrual row + ledger posting + audit in one transaction, under the station row lock.
   * Returns null when the month is already closed.
   */
  close(
    station: StationRef & { partnerId: string; partnerRateBp: number },
    month: Month,
    actorId: string,
    compute: (tx: Prisma.TransactionClient) => Promise<{ revenue: bigint; opex: bigint; share: bigint }>,
    post: (tx: Prisma.TransactionClient, share: bigint) => Promise<unknown>,
  ): Promise<PartnerAccrual | null> {
    return this.prisma.$transaction(async (tx) => {
      await this.lock(tx, station.id);
      if (await tx.partnerAccrual.count({ where: { stationId: station.id, month: month.date } })) return null;
      const { revenue, opex, share } = await compute(tx);
      const row = await tx.partnerAccrual.create({
        data: {
          stationId: station.id,
          month: month.date,
          partnerId: station.partnerId,
          revenue,
          opex,
          rateBp: station.partnerRateBp,
          share,
          closedBy: actorId,
        },
      });
      if (share > 0n) await post(tx, share);
      await recordAudit(tx, {
        actorId,
        action: 'month.close',
        entityId: station.id,
        after: { month: month.key, revenue: String(revenue), opex: String(opex), share: String(share) },
      });
      return row;
    });
  }

  private async lock(tx: Prisma.TransactionClient, stationId: string): Promise<void> {
    await tx.$queryRaw`SELECT 1 FROM stations WHERE id = ${stationId}::uuid FOR UPDATE`;
  }
}
