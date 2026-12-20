import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

/// Parts of `NetworkStats` and `StationStats`.
StatsTotals statsTotalsFromApi(api.StatsTotals t) => StatsTotals(
  revenue: t.revenue,
  energyWh: t.energyWh,
  sessions: t.sessions,
  failedSessions: t.failedSessions,
  chargeSeconds: t.chargeSeconds,
);

List<StatsBucket> statsSeriesFromApi(List<api.StatsBucket> series) => [
  for (final b in series)
    StatsBucket(
      from: almatyTime(b.from),
      revenue: b.revenue,
      sessions: b.sessions,
      energyWh: b.energyWh,
    ),
];
