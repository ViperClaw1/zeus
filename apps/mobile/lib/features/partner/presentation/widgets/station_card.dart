import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Партнёр / Карточка станции» (458:1511): today's numbers and connectors;
/// tap → the station.
// ponytail: one stats request per card (the list has no numbers), only for
// the cards on the screen; a field in StationSummary if partners get dozens.
class PartnerStationTile extends ConsumerWidget {
  const PartnerStationTile({required this.station, super.key});

  final PartnerStation station;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = station;
    final today = ref
        .watch(partnerStatsProvider((id: s.id, period: StatsPeriod.day)))
        .valueOrNull
        ?.totals;
    return PartnerCard(
      onTap: () => unawaited(context.push('/partner/stations/${s.id}')),
      children: [
        Row(
          spacing: 10,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ZeusColors.textPrimary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const ZeusIcon(
                ZeusIcons.flash,
                size: 18,
                color: ZeusColors.brandCyan,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.number, style: ZeusTextStyles.label),
                  Text(
                    s.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZeusTextStyles.captionSmall.copyWith(
                      color: ZeusColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            StationStatePill(state: s.state),
          ],
        ),
        InfoRow(
          l10n.partnerToday,
          today == null ? '—' : l10n.kwh(today.energyWh),
        ),
        InfoRow(
          l10n.partnerSessionsLabel,
          today == null ? '—' : l10n.count(today.sessions),
        ),
        InfoRow(
          l10n.partnerRevenue,
          today == null ? '—' : formatTenge(today.revenue),
        ),
        _connectors(l10n),
      ],
    );
  }

  Widget _connectors(AppLocalizations l10n) {
    final s = station;
    TextSpan part(String text, Color color) => TextSpan(
      text: '  $text',
      style: TextStyle(color: color),
    );
    return Text.rich(
      TextSpan(
        text: '${l10n.partnerConnectors}:',
        children: [
          if (!s.online)
            part(l10n.partnerNoLink, ZeusColors.statusError)
          else ...[
            part(l10n.partnerFree(s.free), ZeusColors.statusSuccessText),
            if (s.charging > 0)
              part(l10n.partnerCharging(s.charging), ZeusColors.actionLink),
          ],
        ],
      ),
      style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textSecondary),
    );
  }
}

class StationStatePill extends StatelessWidget {
  const StationStatePill({required this.state, super.key});

  final PartnerStationState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (state) {
      PartnerStationState.online => StatusPill(
        l10n.partnerOnline,
        color: ZeusColors.statusSuccessText,
      ),
      PartnerStationState.charging => StatusPill(
        l10n.partnerStationCharging,
        color: ZeusColors.actionLink,
        tint: const Color(0x2E45E0FF),
      ),
      PartnerStationState.offline => StatusPill(
        l10n.partnerOffline,
        color: ZeusColors.textSecondary,
      ),
      PartnerStationState.disabled => StatusPill(
        l10n.partnerDisabled,
        color: ZeusColors.textSecondary,
      ),
    };
  }
}
