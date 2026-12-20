import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/finance/presentation/finance_controller.dart';
import 'package:zeus_admin/features/finance/presentation/stats_text.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/finance_toolbar.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/partners_card.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/revenue_card.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/stations_income.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «04 Финансы и аналитика» (344:2517): period, KPI tiles, the revenue chart
/// and income by station. What the API has no data for is left out
/// (admin-panel.md): income structure, payment methods, transactions, PDF.
class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(networkStatsProvider);
    final stats = async.valueOrNull;
    final error = async.isLoading ? null : async.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FinanceToolbar(),
        const SizedBox(height: 24),
        Expanded(
          child: error != null
              ? AdminCard(
                  child: ErrorView(
                    message: AppFailure.from(error).message(l),
                    retryLabel: l.retry,
                    onRetry: () => ref
                      ..invalidate(networkStatsProvider)
                      ..invalidate(todayStatsProvider),
                  ),
                )
              : stats == null
              ? const AdminCard(
                  child: Center(child: CircularProgressIndicator()),
                )
              // The old numbers fade until the chosen period arrives.
              : Opacity(
                  opacity: async.isLoading ? 0.5 : 1,
                  child: ListView(
                    children: [
                      _Kpi(stats: stats),
                      const SizedBox(height: 24),
                      RevenueCard(stats: stats),
                      const SizedBox(height: 20),
                      StationsIncomeCard(stats: stats),
                      const SizedBox(height: 20),
                      const PartnersCard(),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _Kpi extends ConsumerWidget {
  const _Kpi({required this.stats});

  final NetworkStats stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final NetworkStats(:totals, :previous, :period) = stats;
    final today = ref.watch(todayStatsProvider).valueOrNull;
    final check = totals.averageCheck;
    final tiles = [
      ZeusKpiTile(
        value: formatTenge(totals.revenue),
        label: l.kpiRevenue(period.name),
        icon: ZeusIcons.walletMoney,
        trend: l.trend(totals.revenue, previous.revenue, period),
      ),
      ZeusKpiTile(
        value: today == null ? '—' : formatTenge(today.totals.revenue),
        label: l.kpiToday,
        icon: ZeusIcons.dollarCircle,
        trend: today == null
            ? null
            : l.trend(
                today.totals.revenue,
                today.previous.revenue,
                StatsPeriod.day,
              ),
      ),
      ZeusKpiTile(
        value: l.energy(totals.energyWh),
        label: l.kpiEnergy,
        icon: ZeusIcons.electricity,
        trend: l.trend(totals.energyWh, previous.energyWh, period),
      ),
      ZeusKpiTile(
        value: l.count(totals.sessions),
        label: l.kpiSessions,
        icon: ZeusIcons.receipt,
        trend: check == null ? null : l.averageCheck(formatTenge(check)),
      ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [for (final tile in tiles) Expanded(child: tile)],
      ),
    );
  }
}
