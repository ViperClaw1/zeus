import type Redis from 'ioredis';
import type { ReconcileService } from '../payments/reconcile.service';
import type { HealthRepository } from './health.repository';
import { MetricsService } from './metrics.service';

describe('MetricsService', () => {
  const now = new Date('2026-12-18T10:00:00Z');
  const db = {
    stations: async () => [
      { number: 1, online: true, enabled: true, offlineSince: null },
      { number: 2, online: false, enabled: true, offlineSince: new Date('2026-12-18T09:54:00Z') },
      { number: 3, online: false, enabled: false, offlineSince: new Date('2026-12-01T00:00:00Z') },
      { number: 4, online: false, enabled: true, offlineSince: null }, // never connected
    ],
    activeSessions: async () => 2,
    ledgerSum: async () => -5n,
    receipts: async () => ({ pending: 4, stuck: 1 }),
  } as unknown as HealthRepository;
  const redis = {
    xinfo: async (_: string, stream: string) => {
      if (stream === 'ocpp.commands') throw new Error('ERR no such key');
      return [
        ['name', 'other', 'pending', 9, 'lag', 9],
        ['name', 'api', 'consumers', 1, 'pending', 3, 'lag', stream === 'ocpp.events' ? 4 : null],
      ];
    },
  } as unknown as Redis;
  const reconcile = {
    counts: async () => ({ unbalanced: 0, topup_pending: 2, topup_unposted: 0, kaspi_unposted: 1 }),
  } as unknown as ReconcileService;

  it('renders states, offline age, sessions, ledger sum and backlog', async () => {
    const text = await new MetricsService(db, redis, reconcile).render(now);
    expect(text).toContain('zeus_stations{state="online"} 1\n');
    expect(text).toContain('zeus_stations{state="offline"} 2\n');
    expect(text).toContain('zeus_stations{state="disabled"} 1\n');
    expect(text).toContain('zeus_station_offline_seconds{station="2"} 360\n');
    expect(text).not.toContain('station="3"');
    expect(text).not.toContain('station="4"');
    expect(text).toContain('zeus_sessions_active 2\n');
    expect(text).toContain('zeus_ledger_imbalance_tiyn -5\n');
    expect(text).toContain('zeus_stream_backlog{stream="ocpp.events",group="api"} 7\n');
    expect(text).toContain('zeus_stream_backlog{stream="ocpp.command-results",group="api"} 3\n');
    expect(text).toContain('zeus_stream_backlog{stream="ocpp.commands",group="csms"} 0\n');
    expect(text).toContain('# TYPE zeus_station_offline_seconds gauge\n');
    expect(text).toContain('zeus_fiscal_receipts_missing{state="pending"} 4\n');
    expect(text).toContain('zeus_fiscal_receipts_missing{state="stuck"} 1\n');
    expect(text).toContain('zeus_payments_mismatch{kind="topup_pending"} 2\n');
    expect(text).toContain('zeus_payments_mismatch{kind="unbalanced"} 0\n');
  });
});
