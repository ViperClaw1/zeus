import 'package:intl/intl.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

/// Numbers and dates of the partner cabinet in the interface language.
extension PartnerText on AppLocalizations {
  String count(int n) => NumberFormat.decimalPattern(localeName).format(n);

  /// 410 200 → «410,2».
  String kwhNumber(int wh) =>
      NumberFormat('#,##0.#', localeName).format(wh / 1000);

  String kwh(int wh) => energyKwh(kwhNumber(wh));

  /// 3000 → «30%»; different rates of the stations — «30% / 50%».
  String rates(List<int> bp) {
    final percent = NumberFormat('0.##', localeName);
    return bp.isEmpty
        ? '—'
        : bp.map((r) => '${percent.format(r / 100)}%').join(' / ');
  }

  /// «ноябрь».
  String monthName(DateTime month) =>
      DateFormat('LLLL', localeName).format(month);

  /// «Ноябрь 2026».
  String monthTitle(DateTime month) => toBeginningOfSentenceCase(
    DateFormat('LLLL yyyy', localeName).format(month),
  );

  /// «17 ноября».
  String dayMonth(DateTime day) => DateFormat('d MMMM', localeName).format(day);

  /// «17.11.2026».
  String date(DateTime day) => DateFormat('dd.MM.yyyy').format(day);

  String clock(DateTime time) => DateFormat('HH:mm').format(time);

  /// «Сегодня · 20 ноября»; [now] is Almaty wall time.
  String dayTitle(DateTime day, DateTime now) {
    DateTime midnight(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final ago = midnight(now).difference(midnight(day)).inDays;
    return [
      if (ago == 0) partnerToday,
      if (ago == 1) partnerYesterday,
      dayMonth(day),
    ].join(' · ');
  }

  /// «40 мин» or «18 ч».
  String duration(int seconds) {
    final minutes = (seconds / 60).round();
    return minutes < 60
        ? minutesValue(minutes)
        : partnerHours((minutes / 60).round());
  }

  /// «640 КБ» or «2,1 МБ».
  String fileSize(int bytes) => bytes < 1024 * 1024
      ? partnerKb((bytes / 1024).ceil())
      : partnerMb(NumberFormat('0.#', localeName).format(bytes / 1048576));

  /// «14:20 — 14:58», «15:12 · идёт», «13:05 · без зарядки».
  String sessionTitle(PartnerSession s) {
    final from = clock(s.startedAt);
    final end = s.endedAt;
    if (s.active) return '$from · $partnerSessionActive';
    if (s.empty) return '$from · $partnerSessionEmpty';
    return end == null ? from : '$from — ${clock(end)}';
  }

  /// «CCS2 · порт 1»; «—» for a connector removed since.
  String connectorTitle(PartnerConnector? c) {
    final n = c?.number;
    return c == null
        ? '—'
        : [c.type, if (n != null) partnerPort(n)].join(' · ');
  }

  /// Axis label of a bar, short: a phone has 10 px for a day of a month.
  String barLabel(DateTime from, StatsPeriod period) =>
      DateFormat(switch (period) {
        StatsPeriod.day => 'HH',
        StatsPeriod.week => 'E',
        StatsPeriod.month => 'd',
        StatsPeriod.year => 'LLLLL',
      }, localeName).format(from);

  /// «14:00», «20 ноября» or «ноябрь».
  String bucketName(DateTime from, StatsPeriod period) => switch (period) {
    StatsPeriod.day => clock(from),
    StatsPeriod.week || StatsPeriod.month => dayMonth(from),
    StatsPeriod.year => monthName(from),
  };
}
