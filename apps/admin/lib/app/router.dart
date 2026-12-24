import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/placeholder_pages.dart';
import 'package:zeus_admin/app/settings_screen.dart';
import 'package:zeus_admin/features/auth/presentation/code_screen.dart';
import 'package:zeus_admin/features/auth/presentation/phone_screen.dart';
import 'package:zeus_admin/features/auth/presentation/session_controller.dart';
import 'package:zeus_admin/features/cameras/presentation/camera_screen.dart';
import 'package:zeus_admin/features/cameras/presentation/cameras_screen.dart';
import 'package:zeus_admin/features/finance/presentation/finance_screen.dart';
import 'package:zeus_admin/features/partner_cabinet/presentation/partner_cabinet_screen.dart';
import 'package:zeus_admin/features/stations/presentation/station_screen.dart';
import 'package:zeus_admin/features/stations/presentation/stations_screen.dart';
import 'package:zeus_admin/features/support/presentation/support_screen.dart';
import 'package:zeus_admin/features/users/presentation/user_screen.dart';
import 'package:zeus_admin/features/users/presentation/users_screen.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';

/// Signed out → `/login*` only; signed in → never `/login*`, and a section
/// closed to the role → the role's home. Unknown paths pass on to the 404.
String? adminRedirect({required Role? role, required String location}) {
  final onLogin = location.startsWith('/login');
  if (role == null) return onLogin ? null : '/login';
  final open = AdminSection.of(role);
  final closed = AdminSection.values.any(
    (s) => !open.contains(s) && '$location/'.startsWith('${s.path}/'),
  );
  return onLogin || location == '/' || closed ? open.first.path : null;
}

/// Sections live in a [ShellRoute]: the sidebar and topbar stay mounted and
/// only the content swaps, without a page transition (the default desktop
/// zoom transition scaled the whole screen on every sidebar click).
/// Unbuilt sections show «Скоро»; unknown paths — 404
/// in the same layout with nothing selected.
final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<Role?>(ref.read(sessionProvider));
  ref
    ..listen(sessionProvider, (_, role) => session.value = role)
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
    redirect: (_, state) =>
        adminRedirect(role: session.value, location: state.matchedLocation),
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
      // Full screen, without the sidebar (419:11835).
      GoRoute(
        path: '${AdminSection.cameras.path}/:cameraId',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: CameraScreen(id: state.pathParameters['cameraId']!),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(
          section: AdminSection.values.firstWhere(
            (s) => '${state.uri.path}/'.startsWith('${s.path}/'),
          ),
          userId: state.pathParameters['userId'],
          stationId: state.pathParameters['stationId'],
          child: child,
        ),
        routes: [
          for (final section in AdminSection.values)
            GoRoute(
              path: section.path,
              pageBuilder: (context, state) => NoTransitionPage(
                key: state.pageKey,
                child: switch (section) {
                  AdminSection.stations => const StationsScreen(),
                  AdminSection.users => const UsersScreen(),
                  AdminSection.finance => const FinanceScreen(),
                  AdminSection.support => const SupportScreen(),
                  AdminSection.settings => const SettingsScreen(),
                  AdminSection.cameras => const CamerasScreen(),
                  _ => ComingSoonCard(section: section),
                },
              ),
              routes: [
                // Over the list, which keeps its search, tab and page.
                if (section == AdminSection.stations)
                  GoRoute(
                    path: ':stationId',
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: StationScreen(
                        id: state.pathParameters['stationId']!,
                      ),
                    ),
                  ),
                // The list keeps its filter; the chat opens next to it.
                if (section == AdminSection.support)
                  GoRoute(
                    path: ':ticketId',
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: SupportScreen(
                        ticketId: state.pathParameters['ticketId'],
                      ),
                    ),
                  ),
                if (section == AdminSection.users)
                  GoRoute(
                    path: ':userId',
                    pageBuilder: (context, state) => NoTransitionPage(
                      key: state.pageKey,
                      child: UserScreen(id: state.pathParameters['userId']!),
                    ),
                    routes: [
                      GoRoute(
                        path: 'cabinet',
                        pageBuilder: (context, state) => NoTransitionPage(
                          key: state.pageKey,
                          child: PartnerCabinetScreen(
                            partnerId: state.pathParameters['userId']!,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
        ],
      ),
    ],
  );
});
