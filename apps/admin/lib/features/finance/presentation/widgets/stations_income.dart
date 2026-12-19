import 'package:flutter/material.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/finance/presentation/stats_text.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Доход по станциям»: the top five; «Все станции» opens the rest in place —
/// the accountant has no stations section to go to.
class StationsIncomeCard extends StatefulWidget {
  const StationsIncomeCard({required this.stats, super.key});

  final NetworkStats stats;

  @override
  State<StationsIncomeCard> createState() => _StationsIncomeCardState();
}

class _StationsIncomeCardState extends State<StationsIncomeCard> {
  static const _top = 5;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final stations = widget.stats.stations;
    final head = ZeusTextStyles.caption.copyWith(
      fontWeight: FontWeight.w500,
      color: ZeusColors.textSecondary,
    );
    return AdminCard(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(l.incomeTitle, style: ZeusTextStyles.heading3),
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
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
              _Row(station: s, total: widget.stats.totals.revenue),
          ],
        ),
      ),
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
  const _Row({required this.station, required this.total});

  final StationIncome station;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = station;
    final share = total == 0 ? 0.0 : s.revenue / total;
    return Container(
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
          ],
        ),
      ]),
    );
  }
}
