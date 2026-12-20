import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/stats_text.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/app/widgets/stats_parts.dart';
import 'package:zeus_admin/features/stations/domain/station_stats.dart';
import 'package:zeus_admin/features/stations/presentation/station_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Количество потребления»: the period's energy, its peak and the chart.
class StationConsumption extends ConsumerWidget {
  const StationConsumption({required this.stationId, super.key});

  final String stationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return TitledCard(
      title: l.consumptionTitle,
      child: switch (ref.watch(stationStatsProvider(stationId))) {
        AsyncError(:final error) => ErrorView(
          message: AppFailure.from(error).message(l),
          retryLabel: l.retry,
          onRetry: () => ref.invalidate(stationStatsProvider(stationId)),
        ),
        AsyncValue(valueOrNull: final stats?) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            _Summary(stats: stats),
            if (stats.peak == null)
              SizedBox(
                height: 160,
                child: Center(
                  child: Text(
                    l.noEnergy,
                    style: ZeusTextStyles.body.copyWith(
                      color: ZeusColors.textSecondary,
                    ),
                  ),
                ),
              )
            else
              _Chart(stats: stats),
          ],
        ),
        _ => const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator()),
        ),
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.stats});

  final StationStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final StationStats(:totals, :previous, :period, :peak) = stats;
    final trend = l.trend(totals.energyWh, previous.energyWh, period);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 20,
      runSpacing: 8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Text(l.energy(totals.energyWh), style: ZeusTextStyles.heading1),
            if (trend != null)
              TrendPill(text: trend, down: totals.energyWh < previous.energyWh),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          children: [
            if (peak != null)
              StatFact(
                label: l.peakBucket(period.unit),
                value:
                    '${l.bucketShort(peak.from, period)} · '
                    '${l.energy(peak.energyWh)}',
              ),
            StatFact(label: l.kpiSessions, value: l.count(totals.sessions)),
          ],
        ),
      ],
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.stats});

  final StationStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final period = stats.period;
    final compact = NumberFormat.compact(locale: l.localeName);
    return ZeusBarChart(
      axisLabel: (wh) => compact.format(wh / 1000),
      current: stats.currentIndex(almatyTime(DateTime.now())),
      bars: [
        for (final b in stats.series)
          ZeusBar(
            value: b.energyWh,
            label: l.bucketShort(b.from, period),
            tooltip:
                '${l.bucketLong(b.from, period)}\n'
                '${l.energy(b.energyWh)} · ${l.sessionsCount(b.sessions)}',
          ),
      ],
    );
  }
}
