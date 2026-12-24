import { HttpStatus, Injectable } from '@nestjs/common';
import { ProblemException } from '../common/problem';
import { kwh, tenge, xlsx, type Cell, type Sheet } from '../common/xlsx';
import { monthKey } from './month';
import { PartnerAccrualsRepository } from './partner-accruals.repository';
import { PartnerReportRepository, type ReportSession } from './partner-report.repository';

const DATE = /^\d{4}-\d{2}-\d{2}$/;
const DAY_MS = 86_400_000;
const MAX_DAYS = 366;

const money = (t: bigint): Cell => ({ num: tenge(t), format: 'money' });
const station = (n: number) => `ZEUS #${n}`;
/** Almaty wall time, minutes. */
const local = (d: Date) => new Date(d.getTime() + 5 * 3600_000).toISOString().slice(0, 16).replace('T', ' ');

/**
 * Spec partner-mode: the Excel report — sessions, closed months' share and opex of own stations.
 * `partnerId` null — the whole network (admin-panel «Финансы»).
 */
@Injectable()
export class PartnerReportService {
  constructor(
    private readonly repo: PartnerReportRepository,
    private readonly accruals: PartnerAccrualsRepository,
  ) {}

  async build(
    partnerId: string | null,
    q: { from: string | undefined; to: string | undefined; stationId: string | undefined },
  ): Promise<Uint8Array> {
    const { from, to } = period(q.from, q.to);
    if (q.stationId && !(await this.repo.owns(partnerId, q.stationId))) {
      throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found'); // rule 3: foreign = unknown
    }
    const [sessions, all] = await Promise.all([
      this.repo.sessions(partnerId, from.at, to.at, q.stationId),
      this.accruals.accrualsOf(partnerId),
    ]);
    // Closed months touching the period: month key between the keys of `from` and `to`.
    const months = all
      .filter((a) => !q.stationId || a.stationId === q.stationId)
      .filter((a) => monthKey(a.month) >= from.key.slice(0, 7) && monthKey(a.month) <= to.key.slice(0, 7))
      .reverse();
    const opex = await this.accruals.opexOf(months.map((a) => ({ stationId: a.stationId, month: a.month })));
    const number = new Map(months.map((a) => [a.stationId, a.station.number]));
    const sum = (xs: bigint[]) => xs.reduce((s, x) => s + x, 0n);

    return xlsx([
      sessionsSheet(sessions),
      {
        name: 'Начисления',
        widths: [10, 12, 16, 16, 16, 10, 16],
        header: ['Месяц', 'Станция', 'Выручка, ₸', 'Opex, ₸', 'База, ₸', 'Ставка, %', 'Доля, ₸'],
        rows: [
          ...months.map((a) => [
            monthKey(a.month),
            station(a.station.number),
            money(a.revenue),
            money(a.opex),
            money(a.revenue - a.opex),
            { num: tenge(BigInt(a.rateBp)), format: 'money' } as Cell, // basis points → percent, exact
            money(a.share),
          ]),
          [
            'Итого',
            null,
            money(sum(months.map((a) => a.revenue))),
            money(sum(months.map((a) => a.opex))),
            null,
            null,
            money(sum(months.map((a) => a.share))),
          ],
        ],
      },
      {
        name: 'Opex',
        widths: [10, 12, 40, 16],
        header: ['Месяц', 'Станция', 'Статья', 'Сумма, ₸'],
        rows: opex.map((o) => [monthKey(o.month), station(number.get(o.stationId)!), o.item, money(o.amount)]),
      },
    ]);
  }
}

function sessionsSheet(rows: ReportSession[]): Sheet {
  const sum = (f: (r: ReportSession) => bigint) => rows.reduce((s, r) => s + f(r), 0n);
  return {
    name: 'Сессии',
    widths: [18, 12, 12, 16],
    header: ['Рассчитана', 'Станция', 'кВт·ч', 'Сумма, ₸'],
    rows: [
      ...rows.map((r) => [
        local(r.settledAt),
        r.refund ? `${station(r.number)} · возврат` : station(r.number),
        { num: kwh(r.energyWh), format: 'kwh' } as Cell,
        money(r.amount),
      ]),
      [
        `Итого: ${rows.filter((r) => !r.refund).length}`,
        null,
        { num: kwh(sum((r) => r.energyWh)), format: 'kwh' },
        money(sum((r) => r.amount)),
      ],
    ],
  };
}

/** `from`..`to` inclusive Almaty dates → [from 00:00, the day after `to` 00:00). */
function period(fromKey?: string, toKey?: string) {
  const day = (k?: string) => {
    const at = k && DATE.test(k) ? new Date(`${k}T00:00:00+05:00`) : null;
    // Rejects 2026-02-30 and the like: the parsed date must print back as the input.
    return at && new Date(at.getTime() + 5 * 3600_000).toISOString().startsWith(k!) ? { key: k!, at } : null;
  };
  const from = day(fromKey);
  const to = day(toKey);
  if (!from || !to || to.at < from.at || (to.at.getTime() - from.at.getTime()) / DAY_MS >= MAX_DAYS) {
    throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
  }
  return { from, to: { key: to.key, at: new Date(to.at.getTime() + DAY_MS) } };
}
