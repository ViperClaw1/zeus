import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_item.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/share_card.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/station_card.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Главная» (496:23242). Not as in the mock-up: revenue instead of a daily
/// share and no date of the next payout (spec partner-mode), a period switch
/// instead of «Сегодня», no LED, no bell until there are notifications.
class PartnerHomeScreen extends ConsumerStatefulWidget {
  const PartnerHomeScreen({super.key});

  @override
  ConsumerState<PartnerHomeScreen> createState() => _PartnerHomeScreenState();
}

class _PartnerHomeScreenState extends ConsumerState<PartnerHomeScreen> {
  static const List<StatsPeriod> _periods = [
    StatsPeriod.day,
    StatsPeriod.week,
    StatsPeriod.month,
  ];

  StatsPeriod _period = StatsPeriod.day;

  Future<void> _refresh() {
    ref
      ..invalidate(partnerDashboardProvider)
      ..invalidate(partnerStatsProvider)
      ..invalidate(partnerProfileProvider)
      ..invalidate(partnerStationsProvider);
    return Future.wait([
      ref.read(partnerDashboardProvider(_period).future),
      ref.read(partnerStationsProvider.future),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(partnerProfileProvider).valueOrNull;
    final contact = profile?.contactName;
    // The closed month and the debt are the same in every period.
    final today = ref.watch(partnerDashboardProvider(StatsPeriod.day));
    final stations = ref.watch(partnerStationsProvider);
    final list = stations.valueOrNull;
    return PartnerPage(
      title: contact == null
          ? l10n.partnerTabHome
          : l10n.partnerGreeting(contact),
      onRefresh: _refresh,
      children: [
        if (profile != null)
          Text(
            [
              ?profile.name,
              l10n.partnerStations(profile.stationsTotal),
            ].join(' · '),
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
        Loaded(
          value: today,
          onRetry: () => ref.invalidate(partnerDashboardProvider),
          builder: (d) => ShareCard(dashboard: d),
        ),
        ..._income(l10n),
        if (list != null) ..._attention(l10n, list),
        SectionTitle(
          l10n.partnerMyStations,
          action: list == null ? null : l10n.partnerAllCount(list.length),
          onAction: () => context.go('/partner/stations'),
        ),
        Loaded(
          value: stations,
          onRetry: () => ref.invalidate(partnerStationsProvider),
          builder: (list) => Column(
            spacing: 12,
            children: [
              if (list.isEmpty) Text(l10n.partnerNoStations),
              for (final s in list.take(2)) PartnerStationTile(station: s),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _income(AppLocalizations l10n) => [
    SectionTitle(l10n.partnerIncome),
    Segments(
      labels: [for (final p in _periods) l10n.partnerPeriod(p.name)],
      selected: _periods.indexOf(_period),
      onChanged: (i) => setState(() => _period = _periods[i]),
    ),
    Loaded(
      value: ref.watch(partnerDashboardProvider(_period)),
      onRetry: () => ref.invalidate(partnerDashboardProvider(_period)),
      builder: (d) => DarkTiles(
        selected: 2,
        tiles: [
          (value: l10n.kwhNumber(d.energyWh), label: l10n.partnerKwh),
          (value: l10n.count(d.sessions), label: l10n.partnerSessionsLabel),
          (value: formatTenge(d.revenue), label: l10n.partnerRevenue),
        ],
      ),
    ),
  ];

  List<Widget> _attention(AppLocalizations l10n, List<PartnerStation> list) {
    final down = [
      for (final s in list)
        if (s.state == PartnerStationState.offline) s,
    ];
    if (down.isEmpty) return const [];
    return [
      SectionTitle(l10n.partnerAttention, action: '${down.length}'),
      for (final s in down)
        PartnerItem(
          icon: ZeusIcons.danger,
          iconColor: ZeusColors.statusError,
          title: l10n.partnerStationLost(s.number),
          subtitle: s.address,
          onTap: () => unawaited(context.push('/partner/stations/${s.id}')),
        ),
    ];
  }
}
