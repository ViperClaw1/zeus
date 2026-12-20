import 'dart:math' as math;

/// Calendar period in Almaty time; [unit] is what one bar of the chart covers.
enum StatsPeriod {
  day('hour'),
  week('day'),
  month('day'),
  year('month');

  const StatsPeriod(this.unit);

  final String unit;
}

/// Chosen period and a day inside it; null — today.
typedef StatsQuery = ({StatsPeriod period, DateTime? date});

/// Charges that ended in a period, as the month close counts them.
class StatsTotals {
  const StatsTotals({
    required this.revenue,
    required this.energyWh,
    required this.sessions,
    this.failedSessions = 0,
    this.chargeSeconds = 0,
  });

  /// Tiyn.
  final int revenue;

  /// Of the interrupted ones too, like [chargeSeconds].
  final int energyWh;

  /// Completed ones.
  final int sessions;
  final int failedSessions;
  final int chargeSeconds;

  int? get averageCheck => sessions == 0 ? null : revenue ~/ sessions;
}

/// An hour, a day or a month; [from] is Almaty wall time.
class StatsBucket {
  const StatsBucket({
    required this.from,
    required this.revenue,
    required this.sessions,
    this.energyWh = 0,
  });

  final DateTime from;
  final int revenue;
  final int sessions;
  final int energyWh;
}

/// Index of the bar [now] (Almaty wall time) falls into; null — not inside
/// [from]…[to].
int? barAt(
  DateTime now,
  List<StatsBucket> series, {
  required DateTime from,
  required DateTime to,
}) => now.isBefore(from) || !now.isBefore(to)
    ? null
    : series.lastIndexWhere((b) => !b.from.isAfter(now));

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

/// Whole percent from [previous] to [current]; null when there is nothing to
/// compare with.
int? growthPercent(int current, int previous) =>
    previous == 0 ? null : ((current - previous) * 100 / previous).round();
