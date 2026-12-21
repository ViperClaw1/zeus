import 'package:flutter/material.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/stats_text.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/row_card.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/finance/domain/station_month.dart';
import 'package:zeus_admin/features/finance/presentation/widgets/station_month_drawer.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Доход по станциям»: the top five; «Все станции» opens the rest in place —
/// the accountant has no stations section to go to. A row opens the station's
/// month: the last one of the period that has begun.
class StationsIncomeCard extends StatefulWidget {
  const StationsIncomeCard({required this.stats, super.key});

  final NetworkStats stats;

  @override
  State<StationsIncomeCard> createState() => _StationsIncomeCardState();
}

class _StationsIncomeCardState extends State<StationsIncomeCard> {
  static const _top = 5;
  bool _all = false;

  DateTime get _month {
    final now = almatyTime(DateTime.now());
    final last = widget.stats.to.subtract(const Duration(days: 1));
    return monthOf(last.isAfter(now) ? now : last);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stations = widget.stats.stations;
    final head = ZeusTextStyles.caption.copyWith(
      fontWeight: FontWeight.w500,
      color: ZeusColors.textSecondary,
    );
    return LayoutBuilder(
      builder: (context, box) {
        final cards = box.maxWidth < 720;
        return AdminCard(
          radius: 20,
          child: Padding(
            padding: cards
                ? const EdgeInsets.all(16)
                : const EdgeInsets.fromLTRB(24, 18, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.incomeTitle, style: ZeusTextStyles.heading3),
                          Text(
                            l.incomeHint,
                            style: ZeusTextStyles.caption.copyWith(
                              color: ZeusColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (stations.length > _top)
                      TextButton(
                        onPressed: () => setState(() => _all = !_all),
                        child: Text(
                          _all ? l.topStations : l.allStations,
                          style: ZeusTextStyles.label.copyWith(
                            color: ZeusColors.actionLink,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (!cards)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: ZeusColors.surfaceInput,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _cells([
                      Text(l.colStation, style: head),
                      Text(l.kpiSessions, style: head),
                      Text(l.colEnergy, style: head),
                      Text(l.colIncome, style: head),
                      Text(l.colShare, style: head),
                    ]),
                  ),
                for (final s in _all ? stations : stations.take(_top))
                  _Row(
                    card: cards,
                    station: s,
                    total: widget.stats.totals.revenue,
                    onTap: () => StationMonthDrawer.show(context, s, _month),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget _cells(List<Widget> cells) => Row(
  children: [
    for (final (i, cell) in cells.indexed)
      Expanded(flex: const [30, 11, 15, 15, 40][i], child: cell),
  ],
);

class _Row extends StatelessWidget {
  const _Row({
    required this.station,
    required this.total,
    required this.onTap,
    required this.card,
  });

  /// A narrow window: a [RowCard].
  final bool card;
  final StationIncome station;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = station;
    final share = total == 0 ? 0.0 : s.revenue / total;
    if (card) {
      Text plain(String text) => Text(text, style: ZeusTextStyles.body);
      return RowCard(
        title: Text(
          'ZEUS #${s.number} · ${s.address}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: ZeusTextStyles.bodyMedium,
        ),
        onTap: onTap,
        lines: [
          (l.kpiSessions, plain(l.count(s.sessions))),
          (l.colEnergy, plain(l.energy(s.energyWh))),
          (
            l.colIncome,
            Text(formatTenge(s.revenue), style: ZeusTextStyles.label),
          ),
          (l.colShare, plain(l.sharePercent(share))),
        ],
      );
    }
    final row = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: ZeusColors.borderDefault)),
      ),
      child: _cells([
        Text(
          'ZEUS #${s.number} · ${s.address}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ZeusTextStyles.bodyMedium,
        ),
        Text(l.count(s.sessions), style: ZeusTextStyles.body),
        Text(l.energy(s.energyWh), style: ZeusTextStyles.body),
        Text(formatTenge(s.revenue), style: ZeusTextStyles.label),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: share,
                minHeight: 8,
                color: ZeusColors.textPrimary,
                backgroundColor: ZeusColors.surfaceInput,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            SizedBox(
              width: 48,
              child: Text(
                l.sharePercent(share),
                textAlign: TextAlign.end,
                style: ZeusTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w500,
                  color: ZeusColors.textSecondary,
                ),
              ),
            ),
            const ZeusIcon(
              ZeusIcons.arrowRight,
              size: 16,
              color: ZeusColors.textMuted,
            ),
          ],
        ),
      ]),
    );
    return Material(
      type: MaterialType.transparency,
      child: InkWell(onTap: onTap, child: row),
    );
  }
}
