import 'dart:math' as math;

import 'package:zeus_core/zeus_core.dart';

class StationIncome {
  const StationIncome({
    required this.id,
    required this.number,
    required this.address,
    required this.revenue,
    required this.energyWh,
    required this.sessions,
  });

  final String id;
  final int number;
  final String address;
  final int revenue;
  final int energyWh;
  final int sessions;
}

/// `GET /admin/stats`. [from] and [to] (exclusive) are Almaty wall time.
class NetworkStats {
  const NetworkStats({
    required this.period,
    required this.from,
    required this.to,
    required this.totals,
    required this.previous,
    required this.series,
    required this.stations,
  });

  final StatsPeriod period;
  final DateTime from;
  final DateTime to;
  final StatsTotals totals;

  /// The whole period before this one.
  final StatsTotals previous;
  final List<StatsBucket> series;

  /// All stations, the highest revenue first.
  final List<StationIncome> stations;

  int? currentIndex(DateTime now) => barAt(now, series, from: from, to: to);

  /// Mean revenue of a bar; the ones still ahead don't pull it down.
  int averageRevenue(DateTime now) {
    final started = series.where((b) => !b.from.isAfter(now)).length;
    return totals.revenue ~/ math.max(1, started);
  }

  /// The first bar with the highest revenue; null when nothing was earned.
  StatsBucket? get best {
    StatsBucket? top;
    for (final b in series) {
      if (b.revenue > (top?.revenue ?? 0)) top = b;
    }
    return top;
  }
}
