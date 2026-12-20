import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_mobile/features/auth/presentation/auth_controller.dart';
import 'package:zeus_mobile/features/auth/presentation/home_placeholder.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_company_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_contract_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_finance_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_home_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_month_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_payouts_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_profile_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_report_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_sessions_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_settings_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_shell.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_station_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_stations_screen.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_stats_screen.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

/// The partner's shell (ADR-0003): four tabs, and the screens opened from
/// them above the tab bar.
final partnerRoutes = <RouteBase>[
  StatefulShellRoute.indexedStack(
    builder: (_, _, shell) => PartnerShell(shell: shell),
    branches: [
      for (final (path, screen) in [
        ('/partner', const PartnerHomeScreen()),
        ('/partner/stations', const PartnerStationsScreen()),
        ('/partner/finance', const PartnerFinanceScreen()),
        (
          '/partner/profile',
          Consumer(
            builder: (_, ref, _) => PartnerProfileScreen(
              onLogout: ref.read(authControllerProvider.notifier).logout,
            ),
          ),
        ),
      ])
        StatefulShellBranch(
          routes: [GoRoute(path: path, builder: (_, _) => screen)],
        ),
    ],
  ),
  GoRoute(
    path: '/partner/stations/:id',
    builder: (_, state) =>
        PartnerStationScreen(id: state.pathParameters['id']!),
    routes: [
      GoRoute(
        path: 'sessions',
        builder: (_, state) =>
            PartnerSessionsScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: 'stats',
        builder: (_, state) =>
            PartnerStatsScreen(id: state.pathParameters['id']!),
      ),
    ],
  ),
  GoRoute(
    path: '/partner/finance/months/:month',
    builder: (_, state) => PartnerMonthScreen(
      month: DateTime.parse('${state.pathParameters['month']!}-01'),
    ),
  ),
  for (final (path, screen) in const [
    ('/partner/finance/payouts', PartnerPayoutsScreen()),
    ('/partner/finance/report', PartnerReportScreen()),
    ('/partner/profile/company', PartnerCompanyScreen()),
    ('/partner/profile/contract', PartnerContractScreen()),
    ('/partner/profile/settings', PartnerSettingsScreen()),
  ])
    GoRoute(path: path, builder: (_, _) => screen),
  // Support chat (spec support-chat) — phase 5.
  GoRoute(
    path: '/partner/support',
    builder: (context, _) =>
        HomePlaceholder(text: AppLocalizations.of(context).comingSoon),
  ),
];
