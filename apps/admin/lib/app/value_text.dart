import 'package:intl/intl.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';

/// Values every section shows, in the interface language.
extension ValueText on AppLocalizations {
  /// Watt-hours → «46 200 кВт·ч», one decimal when it is not whole.
  String energy(int wh) =>
      energyKwh(NumberFormat('#,##0.#', localeName).format(wh / 1000));

  /// Basis points → «50%», «12,25%».
  String rate(int bp) =>
      '${NumberFormat('0.##', localeName).format(bp / 100)}%';

  String dayDate(DateTime day) => DateFormat('dd.MM.yyyy').format(day);
}
