import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';

/// Sections live in a [ShellRoute]: the sidebar and topbar stay mounted and
/// only the content swaps, without a page transition (the default desktop
/// zoom transition scaled the whole screen on every sidebar click).
/// Sections are empty cards until their PR: stations — PRA4, the rest —
/// «Скоро» in PRA3; login and 404 — PRA2/PRA3.
final routerProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: AdminSection.stations.path,
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AdminSection.stations.path),
      ShellRoute(
        builder: (context, state, child) => AdminShell(
          section: AdminSection.values.firstWhere(
            (s) => s.path == state.uri.path,
          ),
          child: child,
        ),
        routes: [
          for (final section in AdminSection.values)
            GoRoute(
              path: section.path,
              pageBuilder: (context, state) => NoTransitionPage(
                key: state.pageKey,
                child: const AdminCard(),
              ),
            ),
        ],
      ),
    ],
  ),
);
