import 'package:zeus_mobile/l10n/app_localizations.dart';

/// «500 м» (to 10 m) below a kilometre, «1.2 км» from it.
String formatDistance(int meters, AppLocalizations l10n) => meters < 1000
    ? l10n.distanceM((meters / 10).round() * 10)
    : l10n.distanceKm((meters / 1000).toStringAsFixed(1));
