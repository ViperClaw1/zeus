import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/finance/presentation/stats_text.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Общий доход»: total with the trend, mean and best bar, chart. No LED
/// series (there is no such income) and no second period switch.
class RevenueCard extends StatelessWidget {
  const RevenueCard({required this.stats, super.key});

  final NetworkStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final now = almatyTime(DateTime.now());
    return AdminCard(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(l.revenueTitle, style: ZeusTextStyles.heading3),
                Text(
                  '${l.byUnit(stats.period.unit)} · '
                  '${l.periodDates(stats.from, stats.to)}',
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ],
            ),
            _Summary(stats: stats, now: now),
            if (stats.best == null)
              SizedBox(
                height: 160,
                child: Center(
                  child: Text(
                    l.noRevenue,
                    style: ZeusTextStyles.body.copyWith(
                      color: ZeusColors.textSecondary,
                    ),
                  ),
                ),
              )
            else
              _Chart(stats: stats, now: now),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.stats, required this.now});

  final NetworkStats stats;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final NetworkStats(:totals, :previous, :period, :best) = stats;
    final trend = l.trend(totals.revenue, previous.revenue, period);
    // On a narrow window the facts go under the total.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 20,
      runSpacing: 8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Text(formatTenge(totals.revenue), style: ZeusTextStyles.heading1),
            if (trend != null)
              _Trend(text: trend, down: totals.revenue < previous.revenue),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          children: [
            _Fact(
              label: l.averageRevenue(period.unit),
              value: formatTenge(stats.averageRevenue(now)),
            ),
            if (best != null)
              _Fact(
                label: l.bestBucket(period.unit),
                value:
                    '${l.bucketShort(best.from, period)} · '
                    '${formatTenge(best.revenue)}',
              ),
          ],
        ),
      ],
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.stats, required this.now});

  final NetworkStats stats;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final period = stats.period;
    final average = stats.averageRevenue(now);
    final compact = NumberFormat.compact(locale: l.localeName);
    String axis(num tiyn) => compact.format(tiyn / 100);
    return ZeusBarChart(
      axisLabel: axis,
      average: average,
      averageLabel: l.averageShort(axis(average)),
      current: stats.currentIndex(now),
      bars: [
        for (final b in stats.series)
          ZeusBar(
            value: b.revenue,
            label: l.bucketShort(b.from, period),
            tooltip:
                '${l.bucketLong(b.from, period)}\n'
                '${formatTenge(b.revenue)} · ${l.sessionsCount(b.sessions)}',
          ),
      ],
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.text, required this.down});

  final String text;
  final bool down;

  @override
  Widget build(BuildContext context) {
    final color = down ? ZeusColors.statusError : ZeusColors.statusSuccessText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: ZeusTextStyles.caption.copyWith(
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(
        label,
        style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textMuted),
      ),
      Text(value, style: ZeusTextStyles.label),
    ],
  );
}
