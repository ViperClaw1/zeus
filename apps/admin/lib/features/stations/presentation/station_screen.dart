import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/stats_text.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/period_bar.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_stats.dart';
import 'package:zeus_admin/features/stations/presentation/station_controller.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_connectors.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_consumption.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_info.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_parts.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_photos.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_toolbar.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «02 Станция» (655:17594), live from the stations list. No list of charges
/// (no such method in the contract), finance card or camera.
class StationScreen extends ConsumerWidget {
  const StationScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    Widget error(String message) => AdminCard(
      child: ErrorView(
        message: message,
        retryLabel: l.retry,
        onRetry: () => ref.invalidate(stationsProvider),
      ),
    );
    return switch (ref.watch(stationProvider(id))) {
      AsyncValue(valueOrNull: final station?) => _Body(station: station),
      AsyncData() => error(l.stationNotFound),
      AsyncError(error: final e) => error(AppFailure.from(e).message(l)),
      _ => const AdminCard(child: Center(child: CircularProgressIndicator())),
    };
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.station});

  final AdminStation station;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = station;
    final async = ref.watch(stationStatsProvider(s.id));
    // After an error the kept value is of another period.
    final stats = async.hasError ? null : async.valueOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        StationToolbar(station: s),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [
                if (s.state == StationState.offline)
                  OfflineBanner(number: s.number),
                PeriodBar(
                  query: ref.watch(stationStatsQueryProvider),
                  shown: stats == null
                      ? null
                      : (from: stats.from, to: stats.to),
                  onChanged: (q) =>
                      ref.read(stationStatsQueryProvider.notifier).state = q,
                ),
                _Kpi(station: s, stats: stats),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 20,
                        children: [
                          StationConsumption(stationId: s.id),
                          StationConnectors(station: s, stats: stats),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 380,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 20,
                        children: [
                          StationInfo(station: s),
                          StationPhotos(station: s),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Five tiles of the chosen period; «—» until [stats] are there.
class _Kpi extends StatelessWidget {
  const _Kpi({required this.station, required this.stats});

  final AdminStation station;
  final StationStats? stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = stats;
    String value(String Function(StationStats) of) => s == null ? '—' : of(s);
    final average = s?.averageMinutes;
    final failed = s?.totals.failedSessions ?? 0;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          for (final tile in [
            ZeusKpiTile(
              value: l.powerKw(station.maxPowerKw),
              label: l.kpiPower,
              icon: ZeusIcons.flash,
              trend: l.tariffPerKwh(
                formatTenge(station.pricePerKwh, withTiyn: true),
              ),
            ),
            ZeusKpiTile(
              value: value((s) => l.energy(s.totals.energyWh)),
              label: l.kpiConsumed,
              icon: ZeusIcons.electricity,
              trend: s == null
                  ? null
                  : l.trend(s.totals.energyWh, s.previous.energyWh, s.period),
            ),
            ZeusKpiTile(
              value: value((s) {
                final m = s.totals.chargeSeconds ~/ 60;
                return m < 60
                    ? l.chargeMinutes(m)
                    : l.hoursMinutes(m ~/ 60, m % 60);
              }),
              label: l.kpiChargeTime,
              icon: ZeusIcons.clock,
              trend: average == null ? null : l.kpiAverageSession(average),
            ),
            ZeusKpiTile(
              value: value((s) => l.count(s.totals.sessions)),
              label: l.kpiCompleted,
              icon: ZeusIcons.check,
              trend: failed == 0 ? null : l.kpiInterrupted(failed),
            ),
            ZeusKpiTile(
              value: value((s) => formatTenge(s.totals.revenue)),
              label: l.colIncome,
              icon: ZeusIcons.walletMoney,
              trend: s == null
                  ? null
                  : l.trend(s.totals.revenue, s.previous.revenue, s.period),
            ),
          ])
            Expanded(child: tile),
        ],
      ),
    );
  }
}
