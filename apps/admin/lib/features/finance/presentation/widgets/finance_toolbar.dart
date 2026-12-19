import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/finance/presentation/finance_controller.dart';
import 'package:zeus_admin/features/finance/presentation/stats_text.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Period chips and the dates: the dates open a calendar, the period around
/// the picked day is shown.
class FinanceToolbar extends ConsumerWidget {
  const FinanceToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final query = ref.watch(statsQueryProvider);
    final async = ref.watch(networkStatsProvider);
    // After an error the kept value is of another period.
    final stats = async.hasError ? null : async.valueOrNull;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final p in StatsPeriod.values)
          _Chip(
            label: l.periodName(p.name),
            selected: p == query.period,
            onTap: () => ref.read(statsQueryProvider.notifier).state = (
              period: p,
              date: query.date,
            ),
          ),
        _Chip(
          key: const Key('period-dates'),
          label: stats == null
              ? l.pickDate
              : l.periodDates(stats.from, stats.to),
          icon: ZeusIcons.calendar,
          onTap: () => _pick(context, ref, query),
        ),
      ],
    );
  }

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    StatsQuery query,
  ) async {
    final now = almatyTime(DateTime.now());
    final today = DateTime(now.year, now.month, now.day);
    final date = await showDatePicker(
      context: context,
      initialDate: query.date ?? today,
      // The network opened in 2026: nothing to count before.
      firstDate: DateTime(2026),
      lastDate: today,
    );
    if (date != null && context.mounted) {
      ref.read(statsQueryProvider.notifier).state = (
        period: query.period,
        date: date,
      );
    }
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final ZeusIcons? icon;

  @override
  Widget build(BuildContext context) {
    final leading = icon;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? ZeusColors.textPrimary : ZeusColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (leading != null) ZeusIcon(leading),
                Text(
                  label,
                  style: selected
                      ? ZeusTextStyles.label.copyWith(
                          color: ZeusColors.surfaceCard,
                        )
                      : ZeusTextStyles.bodyMedium,
                ),
                if (leading != null)
                  const ZeusIcon(ZeusIcons.arrowDown, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
