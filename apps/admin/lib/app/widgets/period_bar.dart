import 'package:flutter/material.dart';
import 'package:zeus_admin/app/stats_text.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Period chips and the dates ([shown], `to` exclusive; null — not loaded):
/// the dates open a calendar, the period around the picked day is shown.
class PeriodBar extends StatelessWidget {
  const PeriodBar({
    required this.query,
    required this.shown,
    required this.onChanged,
    super.key,
  });

  final StatsQuery query;
  final ({DateTime from, DateTime to})? shown;
  final ValueChanged<StatsQuery> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final p in StatsPeriod.values)
          _Chip(
            label: l.periodName(p.name),
            selected: p == query.period,
            onTap: () => onChanged((period: p, date: query.date)),
          ),
        _Chip(
          key: const Key('period-dates'),
          label: switch (shown) {
            (:final from, :final to) => l.periodDates(from, to),
            null => l.pickDate,
          },
          icon: ZeusIcons.calendar,
          onTap: () => _pick(context),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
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
      onChanged((period: query.period, date: date));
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
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: selected
                        ? ZeusTextStyles.label.copyWith(
                            color: ZeusColors.surfaceCard,
                          )
                        : ZeusTextStyles.bodyMedium,
                  ),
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
