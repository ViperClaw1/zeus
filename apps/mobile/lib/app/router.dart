import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/charge_limit_screen.dart';
import 'package:zeus_mobile/app/client_home_screen.dart';
import 'package:zeus_mobile/app/profile/about_screen.dart';
import 'package:zeus_mobile/app/profile/history_screen.dart';
import 'package:zeus_mobile/app/profile/profile_screen.dart';
import 'package:zeus_mobile/app/profile/settings_screen.dart';
import 'package:zeus_mobile/app/session_screen.dart';
import 'package:zeus_mobile/features/auth/presentation/code_screen.dart';
import 'package:zeus_mobile/features/auth/presentation/home_placeholder.dart';
import 'package:zeus_mobile/features/auth/presentation/phone_screen.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';
import 'package:zeus_mobile/features/auth/presentation/terms_screen.dart';
import 'package:zeus_mobile/features/onboarding/presentation/onboarding_controller.dart';
import 'package:zeus_mobile/features/onboarding/presentation/onboarding_screen.dart';
import 'package:zeus_mobile/features/stations/presentation/qr_scanner_screen.dart';
import 'package:zeus_mobile/features/stations/presentation/qr_start_screen.dart';
import 'package:zeus_mobile/features/stations/presentation/station_screen.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

/// First launch → `/onboarding`; signed out → `/login*` only; signed in →
/// the shell of the role (ADR-0003). A signed-in user never sees onboarding.
String? authRedirect(
  Role? role,
  String location, {
  bool onboardingSeen = true,
}) {
  if (role == null && !onboardingSeen) {
    return location == '/onboarding' ? null : '/onboarding';
  }
  final onLogin = location.startsWith('/login');
  if (role == null) return onLogin ? null : '/login';
  final home = role == Role.partner ? '/partner' : '/client';
  return onLogin || !location.startsWith(home) ? home : null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<Role?>(ref.read(sessionProvider));
  final onboarding = ValueNotifier<bool>(ref.read(onboardingSeenProvider));
  ref
    ..listen(sessionProvider, (_, role) => session.value = role)
    ..listen(onboardingSeenProvider, (_, seen) => onboarding.value = seen)
    ..onDispose(session.dispose)
    ..onDispose(onboarding.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: Listenable.merge([session, onboarding]),
    redirect: (_, state) => authRedirect(
      session.value,
      state.matchedLocation,
      onboardingSeen: onboarding.value,
    ),
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, _) => const PhoneScreen(),
        routes: [
          GoRoute(path: 'terms', builder: (_, _) => const TermsScreen()),
          GoRoute(
            path: 'code',
            builder: (_, state) =>
                CodeScreen(phone: state.uri.queryParameters['phone']!),
          ),
        ],
      ),
      GoRoute(
        path: '/client',
        builder: (_, _) => const ClientHomeScreen(),
        routes: [
          GoRoute(
            path: 'stations/:id',
            builder: (_, state) => StationScreen(
              id: state.pathParameters['id']!,
              connector: int.tryParse(state.uri.queryParameters['c'] ?? ''),
            ),
          ),
          GoRoute(path: 'scan', builder: (_, _) => const QrScannerScreen()),
          GoRoute(
            path: 'qr/:id',
            builder: (_, state) => QrStartScreen(
              stationId: state.pathParameters['id']!,
              connector: int.tryParse(state.uri.queryParameters['c'] ?? ''),
            ),
          ),
          GoRoute(
            path: 'charge',
            builder: (_, state) => ChargeLimitScreen(
              stationId: state.uri.queryParameters['station']!,
              connectorId: state.uri.queryParameters['connector']!,
            ),
          ),
          GoRoute(
            path: 'session/:id',
            builder: (_, state) =>
                SessionScreen(id: state.pathParameters['id']!),
          ),
          // Top-up (Kaspi / card) — Н7.
          GoRoute(
            path: 'topup',
            builder: (context, _) =>
                HomePlaceholder(text: AppLocalizations.of(context).comingSoon),
          ),
          // Support chat (spec support-chat) — phase 5.
          GoRoute(
            path: 'support',
            builder: (context, _) =>
                HomePlaceholder(text: AppLocalizations.of(context).comingSoon),
          ),
          GoRoute(
            path: 'profile',
            builder: (_, _) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'settings',
                builder: (_, _) => const SettingsScreen(),
              ),
              GoRoute(
                path: 'history',
                builder: (_, _) => const HistoryScreen(),
              ),
              GoRoute(
                path: 'about',
                builder: (_, _) => const AboutScreen(),
                routes: [
                  GoRoute(
                    path: 'terms',
                    builder: (_, _) => const TermsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/partner',
        builder: (context, _) => _placeholder(context, (l) => l.partnerHome),
      ),
    ],
  );
});

HomePlaceholder _placeholder(
  BuildContext context,
  String Function(AppLocalizations) text,
) {
  final l10n = AppLocalizations.of(context);
  return HomePlaceholder(text: text(l10n), logoutLabel: l10n.logout);
}
