import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';

/// One route per sidebar section. Sections are empty cards until their PR:
/// stations — PRA4, the rest — «Скоро» in PRA3; login and 404 — PRA2/PRA3.
final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: AdminSection.stations.path,
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AdminSection.stations.path),
      for (final section in AdminSection.values)
        GoRoute(
          path: section.path,
          builder: (context, _) => AdminShell(
            section: section,
            subtitle: section == AdminSection.stations
                ? AppLocalizations.of(context).stationsSubtitle
                : null,
            child: const AdminCard(),
          ),
        ),
    ],
  ),
);
