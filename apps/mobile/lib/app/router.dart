import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/auth/presentation/code_screen.dart';
import 'package:zeus_mobile/features/auth/presentation/home_placeholder.dart';
import 'package:zeus_mobile/features/auth/presentation/phone_screen.dart';
import 'package:zeus_mobile/features/auth/presentation/session_controller.dart';
import 'package:zeus_mobile/features/auth/presentation/terms_screen.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

/// Signed out → `/login*` only; signed in → the shell of the role (ADR-0003).
String? authRedirect(Role? role, String location) {
  final onLogin = location.startsWith('/login');
  if (role == null) return onLogin ? null : '/login';
  final home = role == Role.partner ? '/partner' : '/client';
  return onLogin || !location.startsWith(home) ? home : null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<Role?>(ref.read(sessionProvider));
  ref
    ..listen(sessionProvider, (_, role) => session.value = role)
    ..onDispose(session.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: session,
    redirect: (_, state) => authRedirect(session.value, state.matchedLocation),
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const PhoneScreen(mode: Role.client),
        routes: [
          GoRoute(
            path: 'partner',
            builder: (_, _) => const PhoneScreen(mode: Role.partner),
          ),
          GoRoute(path: 'terms', builder: (_, _) => const TermsScreen()),
          GoRoute(
            path: 'code',
            builder: (_, state) => CodeScreen(
              phone: state.uri.queryParameters['phone']!,
              mode: Role.values.byName(state.uri.queryParameters['mode']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/client',
        builder: (context, _) => _home(context, partner: false),
      ),
      GoRoute(
        path: '/partner',
        builder: (context, _) => _home(context, partner: true),
      ),
    ],
  );
});

HomePlaceholder _home(BuildContext context, {required bool partner}) {
  final l10n = AppLocalizations.of(context);
  return HomePlaceholder(
    text: partner ? l10n.partnerHome : l10n.clientHome,
    logoutLabel: l10n.logout,
  );
}
