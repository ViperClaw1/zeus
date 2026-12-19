import 'package:intl/intl.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';

/// Numbers and dates of the finance section in the interface language.
extension StatsText on AppLocalizations {
  String count(int n) => NumberFormat.decimalPattern(localeName).format(n);

  /// Watt-hours → «46 200 кВт·ч», one decimal when it is not whole.
  String energy(int wh) =>
      energyKwh(NumberFormat('#,##0.#', localeName).format(wh / 1000));

  /// 0.143 → «14,3%».
  String sharePercent(double share) =>
      '${NumberFormat('0.#', localeName).format(share * 100)}%';

  /// Basis points → «50%», «12,25%».
  String rate(int bp) =>
      '${NumberFormat('0.##', localeName).format(bp / 100)}%';

  /// «Ноябрь 2026».
  String monthTitle(DateTime month) => toBeginningOfSentenceCase(
    DateFormat('LLLL yyyy', localeName).format(month),
  );

  String dayDate(DateTime day) => DateFormat('dd.MM.yyyy').format(day);

  /// «+14% к прошлому месяцу»; null when there is nothing to compare with.
  String? trend(int current, int previous, StatsPeriod period) {
    final p = growthPercent(current, previous);
    if (p == null) return null;
    final sign = p > 0
        ? '+'
        : p < 0
        ? '−'
        : '';
    return trendToPrevious('$sign${p.abs()}', period.name);
  }

  /// «19.12.2026» or «01.12.2026 — 31.12.2026»; [to] is exclusive.
  String periodDates(DateTime from, DateTime to) {
    final last = to.subtract(const Duration(days: 1));
    final first = dayDate(from);
    return last.isAfter(from) ? '$first — ${dayDate(last)}' : first;
  }

  /// Axis label of a bar: «14:00», «20 дек.» or «дек.».
  String bucketShort(DateTime from, StatsPeriod period) =>
      _bucket(from, period, day: 'd MMM', month: 'LLL');

  String bucketLong(DateTime from, StatsPeriod period) =>
      _bucket(from, period, day: 'd MMMM', month: 'LLLL yyyy');

  String _bucket(
    DateTime from,
    StatsPeriod period, {
    required String day,
    required String month,
  }) => DateFormat(switch (period) {
    StatsPeriod.day => 'HH:mm',
    StatsPeriod.week || StatsPeriod.month => day,
    StatsPeriod.year => month,
  }, localeName).format(from);
}
