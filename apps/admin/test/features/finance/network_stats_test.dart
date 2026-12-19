import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/finance/data/finance_repository.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_api/zeus_api.dart' as api;

import '../../helpers.dart';

void main() {
  test('growth: whole percent, nothing to compare with → null', () {
    expect(growthPercent(114, 100), 14);
    expect(growthPercent(50, 100), -50);
    expect(growthPercent(0, 100), -100);
    expect(growthPercent(100, 0), isNull);
  });

  test('a running month: the mean is over the days that started', () {
    // Day n earned n × 1 000 ₸ until the 4th.
    final stats = networkStats(days: [1, 2, 3, 4, ...List.filled(26, 0)]);
    final now = DateTime.utc(2026, 11, 4, 9);
    expect(stats.averageRevenue(now), 250000);
    expect(stats.currentIndex(now), 3);
    expect(stats.best?.from.day, 4);
  });

  test('a finished period has no current bar and a mean over all of it', () {
    final stats = networkStats(days: [30, ...List.filled(29, 0)]);
    final now = DateTime.utc(2026, 12);
    expect(stats.currentIndex(now), isNull);
    expect(stats.averageRevenue(now), 100000);
  });

  test('no revenue → no best bar, no average check', () {
    final stats = networkStats(days: List.filled(30, 0));
    expect(stats.best, isNull);
    expect(stats.totals.averageCheck, isNull);
  });

  test('API → domain: Almaty time, the name when there is no address', () {
    Map<String, Object?> totals(int revenue) => {
      'revenue': revenue,
      'energyWh': 1500,
      'sessions': 2,
      'failedSessions': 0,
      'chargeSeconds': 60,
    };
    final stats = networkStatsFromApi(
      StatsPeriod.month,
      api.NetworkStats.fromJson({
        'from': '2026-10-31T19:00:00.000Z',
        'to': '2026-11-30T19:00:00.000Z',
        'totals': totals(46600),
        'previous': totals(40000),
        'series': [
          {
            'from': '2026-10-31T19:00:00.000Z',
            'revenue': 46600,
            'energyWh': 1500,
            'sessions': 2,
          },
        ],
        'stations': [
          {
            'stationId': 's1',
            'number': 24,
            'name': 'Манаса',
            'address': null,
            'revenue': 46600,
            'energyWh': 1500,
            'sessions': 2,
          },
        ],
      }),
    );
    expect(stats.from, DateTime.utc(2026, 11));
    expect(stats.to, DateTime.utc(2026, 12));
    expect(stats.series.single.from.day, 1);
    expect(stats.totals.averageCheck, 23300);
    expect(stats.previous.revenue, 40000);
    expect(stats.stations.single.address, 'Манаса');
  });
}
