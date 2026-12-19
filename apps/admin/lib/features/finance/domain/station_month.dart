/// One opex line of a station's month; [amount] in tiyn.
class OpexItem {
  const OpexItem({required this.id, required this.item, required this.amount});

  final String id;
  final String item;
  final int amount;
}

/// Why «Закрыть месяц» is not available.
enum CloseBlock { zeusStation, monthRunning, noOpex }

/// `StationMonth`: revenue, opex and the partner's share for one month. Money
/// is tiyn and counted by the server; preliminary until closed.
class StationMonth {
  const StationMonth({
    required this.revenue,
    required this.opex,
    required this.opexTotal,
    required this.shareBase,
    required this.rateBp,
    required this.share,
    required this.closedAt,
  });

  final int revenue;
  final List<OpexItem> opex;
  final int opexTotal;

  /// Revenue − opex; may be negative.
  final int shareBase;

  /// Basis points; null — a ZEUS station, nobody to share with.
  final int? rateBp;
  final int share;

  /// Almaty wall time; null — the month is open.
  final DateTime? closedAt;

  /// [month] — its first day, [now] — Almaty wall time. The server also waits
  /// 10 minutes after the month and refuses a ZEUS station; opex is checked
  /// only here (partner-mode.md: «Пока opex не внесён, месяц не закрывается»).
  CloseBlock? closeBlock(DateTime month, DateTime now) {
    if (rateBp == null) return CloseBlock.zeusStation;
    final from = nextMonth(month).add(const Duration(minutes: 10));
    if (now.isBefore(from)) return CloseBlock.monthRunning;
    return opex.isEmpty ? CloseBlock.noOpex : null;
  }
}

/// First day of the month [day] is in, as Almaty wall time (UTC fields).
DateTime monthOf(DateTime day) => DateTime.utc(day.year, day.month);

DateTime nextMonth(DateTime month) => DateTime.utc(month.year, month.month + 1);

DateTime previousMonth(DateTime month) =>
    DateTime.utc(month.year, month.month - 1);

/// `YYYY-MM`, as in the URL.
String monthKey(DateTime month) => month.toIso8601String().substring(0, 7);
