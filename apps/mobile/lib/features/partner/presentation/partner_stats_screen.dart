import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/domain/quiet_time.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Статистика · ZEUS #24» (496:23401). Revenue instead of a daily share, no
/// uptime: the history of the link is not kept (spec partner-mode).
class PartnerStatsScreen extends ConsumerStatefulWidget {
  const PartnerStatsScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<PartnerStatsScreen> createState() => _PartnerStatsScreenState();
}

class _PartnerStatsScreenState extends ConsumerState<PartnerStatsScreen> {
  StatsPeriod _period = StatsPeriod.day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final station = ref
        .watch(partnerStationProvider(widget.id))
        .valueOrNull
        ?.station;
    final query = (id: widget.id, period: _period);
    return PartnerPage(
      title: [l10n.partnerStats, ?station?.number].join(' · '),
      back: true,
      onRefresh: () => ref.refresh(partnerStatsProvider(query).future),
      children: [
        Segments(
          labels: [
            for (final p in StatsPeriod.values) l10n.partnerPeriod(p.name),
          ],
          selected: _period.index,
          onChanged: (i) => setState(() => _period = StatsPeriod.values[i]),
        ),
        Loaded(
          value: ref.watch(partnerStatsProvider(query)),
          onRetry: () => ref.invalidate(partnerStatsProvider(query)),
          builder: (stats) => _Stats(
            stats: stats,
            connectors: station?.connectors ?? const [],
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.stats, required this.connectors});

  final StationStats stats;
  final List<PartnerConnector> connectors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = stats.totals;
    return Column(
      spacing: 12,
      children: [
        DarkTiles(
          selected: 0,
          tiles: [
            (value: l10n.kwhNumber(t.energyWh), label: l10n.partnerKwh),
            (value: l10n.count(t.sessions), label: l10n.partnerSessionsLabel),
            (value: formatTenge(t.revenue), label: l10n.partnerRevenue),
          ],
        ),
        _chart(l10n),
        if (connectors.isNotEmpty)
          PartnerCard(
            title: l10n.partnerByConnector,
            children: [
              for (final c in connectors)
                InfoRow(
                  [
                    if (c.number != null) '${c.number}',
                    c.type,
                    l10n.partnerSessionsCount(
                      stats.connectors[c.id]?.sessions ?? 0,
                    ),
                  ].join(' · '),
                  l10n.kwh(stats.connectors[c.id]?.energyWh ?? 0),
                ),
            ],
          ),
        ..._load(l10n),
      ],
    );
  }

  Widget _chart(AppLocalizations l10n) {
    final period = stats.period;
    final trend = growthPercent(
      stats.totals.energyWh,
      stats.previous.energyWh,
    );
    return PartnerCard(
      title: l10n.partnerConsumption(period.unit),
      trailing: trend == null
          ? null
          : StatusPill(
              l10n.partnerTrend(
                '${trend > 0
                    ? '+'
                    : trend < 0
                    ? '−'
                    : ''}${trend.abs()}',
                period.name,
              ),
              color: trend < 0
                  ? ZeusColors.statusError
                  : ZeusColors.statusSuccessText,
            ),
      children: [
        Text(l10n.kwh(stats.totals.energyWh), style: ZeusTextStyles.heading1),
        const SizedBox(height: 4),
        ZeusBarChart(
          bars: [
            for (final b in stats.series)
              ZeusBar(
                value: b.energyWh,
                label: l10n.barLabel(b.from, period),
                tooltip:
                    '${l10n.bucketName(b.from, period)} · '
                    '${l10n.kwh(b.energyWh)}',
              ),
          ],
          axisLabel: (wh) => l10n.kwhNumber(wh.round()),
          current: stats.currentIndex(almatyTime(DateTime.now())),
        ),
      ],
    );
  }

  /// «Загруженность»: nothing to say about a period without charges.
  List<Widget> _load(AppLocalizations l10n) {
    final peak = stats.peak;
    if (peak == null) return const [];
    final period = stats.period;
    final quiet = period == StatsPeriod.day
        ? quietTime(stats.series, almatyTime(DateTime.now()))
        : null;
    return [
      PartnerCard(
        title: l10n.partnerLoad,
        children: [
          InfoRow(
            l10n.partnerPeak(period.unit),
            '${l10n.bucketName(peak.from, period)} · '
            '${l10n.kwh(peak.energyWh)}',
          ),
          if (quiet != null)
            InfoRow(
              l10n.partnerQuiet,
              '${l10n.clock(quiet.from)} — ${l10n.clock(quiet.to)}',
              color: ZeusColors.statusSuccessText,
            ),
        ],
      ),
    ];
  }
}
