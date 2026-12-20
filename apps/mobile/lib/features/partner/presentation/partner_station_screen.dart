import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/widgets/station_photos.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_item.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/reset_sheet.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/station_card.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/station_sections.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Станция ZEUS #24» (496:23292) and the one without link (496:23732).
/// Not shown: the share of a day, the model and the firmware, how long there
/// is no link — the API does not give them to a partner.
class PartnerStationScreen extends ConsumerWidget {
  const PartnerStationScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final card = ref.watch(partnerStationProvider(id));
    final station = card.valueOrNull?.station;
    return PartnerPage(
      title: station?.number ?? l10n.station,
      back: true,
      onRefresh: () {
        ref
          ..invalidate(partnerStatsProvider)
          ..invalidate(partnerSessionsProvider(id));
        return ref.refresh(partnerStationProvider(id).future);
      },
      children: [
        if (card.valueOrNull case final c?)
          ..._sections(context, l10n, c)
        else
          Loaded(
            value: card,
            onRetry: () => ref.invalidate(partnerStationProvider(id)),
            builder: (_) => const SizedBox.shrink(),
          ),
      ],
    );
  }

  List<Widget> _sections(
    BuildContext context,
    AppLocalizations l10n,
    PartnerStationCard card,
  ) {
    final s = card.station;
    return [
      StationPhotos(urls: card.photos),
      Row(
        spacing: 8,
        children: [
          const ZeusIcon(ZeusIcons.location, size: 16),
          Expanded(
            child: Text(
              '${s.address} · ${l10n.powerKw(s.maxPowerKw)}',
              style: ZeusTextStyles.caption.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
          ),
          StationStatePill(state: s.state),
        ],
      ),
      if (!s.online)
        PartnerItem(
          icon: ZeusIcons.danger,
          iconColor: ZeusColors.statusError,
          title: l10n.partnerNoLink,
          subtitle: l10n.partnerNoLinkHint,
        ),
      StationToday(id: s.id, pricePerKwh: card.pricePerKwh),
      PartnerCard(
        title: l10n.partnerConnectors,
        children: [for (final c in s.connectors) ConnectorRow(connector: c)],
      ),
      StationRecentSessions(station: s),
      ZeusButton(
        label: l10n.partnerStationStats,
        type: ZeusButtonType.outline,
        onPressed: () =>
            unawaited(context.push('/partner/stations/${s.id}/stats')),
      ),
      if (s.online)
        ZeusButton(
          label: l10n.partnerReset,
          trailing: const ZeusIcon(
            ZeusIcons.refresh,
            color: ZeusColors.brandCyan,
          ),
          onPressed: () => unawaited(ResetSheet.show(context, s.id)),
        )
      else
        // A station without link does not get the command.
        ZeusButton(
          label: l10n.partnerWriteSupport,
          onPressed: () => unawaited(context.push('/partner/support')),
        ),
    ];
  }
}

/// Tiles and «Сегодня» (496:23301, 496:23305).
class StationToday extends ConsumerWidget {
  const StationToday({required this.id, required this.pricePerKwh, super.key});

  final String id;
  final int pricePerKwh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final query = (id: id, period: StatsPeriod.day);
    return Loaded(
      value: ref.watch(partnerStatsProvider(query)),
      onRetry: () => ref.invalidate(partnerStatsProvider(query)),
      builder: (stats) {
        final t = stats.totals;
        final minutes = stats.averageMinutes;
        final charges = t.sessions + t.failedSessions;
        return Column(
          spacing: 12,
          children: [
            DarkTiles(
              selected: 0,
              tiles: [
                (value: l10n.kwhNumber(t.energyWh), label: l10n.partnerKwh),
                (
                  value: l10n.count(t.sessions),
                  label: l10n.partnerSessionsLabel,
                ),
                (
                  value: l10n.duration(t.chargeSeconds),
                  label: l10n.partnerChargeTime,
                ),
              ],
            ),
            PartnerCard(
              title: l10n.partnerToday,
              children: [
                InfoRow(l10n.partnerRevenue, formatTenge(t.revenue)),
                InfoRow(
                  l10n.partnerAverageSession,
                  minutes == null
                      ? '—'
                      : '${l10n.kwh(t.energyWh ~/ charges)} · '
                            '${l10n.minutesValue(minutes)}',
                ),
                InfoRow(
                  l10n.partnerTariff,
                  l10n.partnerPricePerKwh(
                    formatTenge(pricePerKwh, withTiyn: true),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
