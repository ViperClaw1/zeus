import { Inject, Injectable } from '@nestjs/common';
import type Redis from 'ioredis';
import { MAX_ATTEMPTS } from '../fiscal/providers/fiscal.provider';
import { HealthRepository } from './health.repository';
import { REDIS } from '../infra/infra.module';
import { ReconcileService } from '../payments/reconcile.service';

/** Stream → consumer group whose backlog is watched (ADR-0012). */
const GROUPS: [stream: string, group: string][] = [
  ['ocpp.events', 'api'],
  ['ocpp.command-results', 'api'],
  ['ocpp.commands', 'csms'],
];

type Sample = [labels: string, value: number | bigint];

/**
 * Prometheus text format for the API port 9464 (not routed by Caddy).
 * Computed per scrape from Postgres and Redis. Labels carry station numbers
 * and stream names only: alerts go to Telegram, outside KZ (architecture §9).
 */
@Injectable()
export class MetricsService {
  constructor(
    private readonly db: HealthRepository,
    @Inject(REDIS) private readonly redis: Redis,
    private readonly reconcile: ReconcileService,
  ) {}

  async render(now = new Date()): Promise<string> {
    const [stations, active, ledger, backlog, receipts, mismatches] = await Promise.all([
      this.db.stations(),
      this.db.activeSessions(),
      this.db.ledgerSum(),
      Promise.all(GROUPS.map(([s, g]) => this.backlog(s, g))),
      this.db.receipts(MAX_ATTEMPTS),
      this.reconcile.counts(now),
    ]);
    const state = (s: (typeof stations)[number]) => (!s.enabled ? 'disabled' : s.online ? 'online' : 'offline');
    const states = ['online', 'offline', 'disabled'].map((k): Sample => [
      `state="${k}"`,
      stations.filter((s) => state(s) === k).length,
    ]);
    const offline = stations
      .filter((s) => state(s) === 'offline' && s.offlineSince)
      .map((s): Sample => [`station="${s.number}"`, Math.round((now.getTime() - s.offlineSince!.getTime()) / 1000)]);
    return [
      gauge('zeus_stations', 'Stations by state.', states),
      gauge('zeus_station_offline_seconds', 'Seconds since an enabled station went offline.', offline),
      gauge('zeus_sessions_active', 'Charging sessions not completed or failed.', [['', active]]),
      gauge('zeus_ledger_imbalance_tiyn', 'Sum of all ledger entries; must be 0.', [['', ledger]]),
      gauge(
        'zeus_stream_backlog',
        'Stream entries not yet acknowledged by the group.',
        GROUPS.map(([s, g], i): Sample => [`stream="${s}",group="${g}"`, backlog[i]!]),
      ),
      gauge('zeus_fiscal_receipts_missing', 'Paid sessions without a fiscal receipt.', [
        ['state="pending"', receipts.pending],
        ['state="stuck"', receipts.stuck],
      ]),
      gauge(
        'zeus_payments_mismatch',
        'Payments the reconciliation finds wrong, by kind (runbooks/payments-reconciliation.md).',
        Object.entries(mismatches).map(([kind, n]): Sample => [`kind="${kind}"`, n]),
      ),
    ].join('');
  }

  /** pending + lag of the group; 0 while the stream or group does not exist yet. */
  private async backlog(stream: string, group: string): Promise<number> {
    const groups = (await this.redis.xinfo('GROUPS', stream).catch(() => [])) as unknown[][];
    for (const fields of groups) {
      const f = new Map<unknown, unknown>();
      for (let i = 0; i + 1 < fields.length; i += 2) f.set(fields[i], fields[i + 1]);
      if (f.get('name') === group) return Number(f.get('pending') ?? 0) + Number(f.get('lag') ?? 0);
    }
    return 0;
  }
}

function gauge(name: string, help: string, samples: Sample[]): string {
  const lines = samples.map(([labels, v]) => `${name}${labels ? `{${labels}}` : ''} ${v}\n`);
  return `# HELP ${name} ${help}\n# TYPE ${name} gauge\n${lines.join('')}`;
}
