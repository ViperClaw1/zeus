import 'package:zeus_admin/features/finance/domain/network_stats.dart';

/// `GET /admin/stations/{id}/stats`. [from] and [to] (exclusive) are Almaty
/// wall time.
class StationStats {
  const StationStats({
    required this.period,
    required this.from,
    required this.to,
    required this.totals,
    required this.previous,
    required this.series,
    this.connectors = const {},
  });

  final StatsPeriod period;
  final DateTime from;
  final DateTime to;
  final StatsTotals totals;

  /// The whole period before this one.
  final StatsTotals previous;
  final List<StatsBucket> series;

  /// By connector id; a connector without charges may be missing.
  final Map<String, ({int sessions, int energyWh})> connectors;

  int? currentIndex(DateTime now) => barAt(now, series, from: from, to: to);

  /// The first bar with the most energy; null when there was none.
  StatsBucket? get peak {
    StatsBucket? top;
    for (final b in series) {
      if (b.energyWh > (top?.energyWh ?? 0)) top = b;
    }
    return top;
  }

  /// Mean length of a charge, the interrupted ones too; null — no charges.
  int? get averageMinutes {
    final n = totals.sessions + totals.failedSessions;
    return n == 0 ? null : (totals.chargeSeconds / n / 60).round();
  }
}
