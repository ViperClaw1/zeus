import { Injectable } from '@nestjs/common';
import { PrismaService } from '../infra/infra.module';
import { type IssuedReceipt, MAX_ATTEMPTS, type ReceiptRequest } from './providers/fiscal.provider';

/** Pause between tries of one session. */
export const RETRY_AFTER_SEC = 60;

export interface TestReceipt {
  number: string | null;
  stationNumber: number;
  address: string | null;
  energyWh: number;
  pricePerKwh: bigint;
  cost: bigint;
  settledAt: Date | null;
}

/** Receipt columns of `charging_sessions`; money never moves here. */
@Injectable()
export class FiscalRepository {
  constructor(private readonly prisma: PrismaService) {}

  /**
   * Takes up to `limit` paid sessions without a receipt and books a try on them.
   * SKIP LOCKED: a second API replica takes other rows, never the same session twice.
   */
  claim(limit: number): Promise<ReceiptRequest[]> {
    return this.prisma.$queryRaw<ReceiptRequest[]>`
      UPDATE charging_sessions s
      SET receipt_attempts = s.receipt_attempts + 1, receipt_tried_at = now()
      WHERE s.id IN (
        SELECT id FROM charging_sessions
        WHERE settled_at IS NOT NULL AND cost > 0 AND receipt_url IS NULL
          AND receipt_attempts < ${MAX_ATTEMPTS}
          AND (receipt_tried_at IS NULL OR receipt_tried_at < now() - make_interval(secs => ${RETRY_AFTER_SEC}))
        ORDER BY settled_at
        LIMIT ${limit}
        FOR UPDATE SKIP LOCKED)
      RETURNING s.id AS "sessionId", s.cost AS total, s.energy_wh AS "energyWh",
                s.price_per_kwh AS "pricePerKwh", s.settled_at AS "paidAt"`;
  }

  async issued(sessionId: string, r: IssuedReceipt): Promise<void> {
    await this.prisma.chargingSession.update({
      where: { id: sessionId },
      data: { receiptNumber: r.number, receiptUrl: r.url, receiptError: null },
    });
  }

  async failed(sessionId: string, error: string): Promise<void> {
    await this.prisma.chargingSession.update({ where: { id: sessionId }, data: { receiptError: error.slice(0, 500) } });
  }

  async testReceipt(sessionId: string): Promise<TestReceipt | null> {
    const s = await this.prisma.chargingSession.findUnique({
      where: { id: sessionId },
      include: { station: { select: { number: true, address: true } } },
    });
    if (!s?.receiptUrl) return null;
    return {
      number: s.receiptNumber,
      stationNumber: s.station.number,
      address: s.station.address,
      energyWh: s.energyWh,
      pricePerKwh: s.pricePerKwh,
      cost: s.cost,
      settledAt: s.settledAt,
    };
  }
}
