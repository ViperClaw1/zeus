import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/placeholder_pages.dart';
import 'package:zeus_admin/features/auth/presentation/code_screen.dart';
import 'package:zeus_admin/features/auth/presentation/phone_screen.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_admin/features/stations/presentation/stations_screen.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';

/// Signed out → `/login*` only; signed in → never `/login*`.
String? adminRedirect({required bool signedIn, required String location}) {
  final onLogin = location.startsWith('/login');
  if (!signedIn) return onLogin ? null : '/login';
  return onLogin || location == '/' ? AdminSection.stations.path : null;
}

/// Sections live in a [ShellRoute]: the sidebar and topbar stay mounted and
/// only the content swaps, without a page transition (the default desktop
/// zoom transition scaled the whole screen on every sidebar click).
/// Unbuilt sections show «Скоро»; unknown paths — 404
/// in the same layout with nothing selected.
final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<bool>(ref.read(sessionProvider));
  ref
    ..listen(sessionProvider, (_, signedIn) => session.value = signedIn)
    ..onDispose(session.dispose);

  return GoRouter(
    initialLocation: AdminSection.stations.path,
    refreshListenable: session,
    errorPageBuilder: (context, state) {
      final l = AppLocalizations.of(context);
      return NoTransitionPage(
        key: state.pageKey,
        child: AdminShell(
          title: l.notFoundTitle,
          subtitle: l.notFoundSubtitle,
          child: const NotFoundCard(),
        ),
      );
    },
    redirect: (_, state) => adminRedirect(
      signedIn: session.value,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (_, state) =>
            NoTransitionPage(key: state.pageKey, child: const PhoneScreen()),
        routes: [
          GoRoute(
            path: 'code',
            pageBuilder: (_, state) => NoTransitionPage(
              key: state.pageKey,
              child: CodeScreen(
                phone: state.uri.queryParameters['phone'] ?? '',
              ),
            ),
          ),
        ],
      ),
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
                child: section == AdminSection.stations
                    ? const StationsScreen()
                    : ComingSoonCard(section: section),
              ),
            ),
        ],
      ),
    ],
  );
});
