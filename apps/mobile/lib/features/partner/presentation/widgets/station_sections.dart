import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_text.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_page.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «1 · CCS2 · 120 кВт» and its status (496:23315).
class ConnectorRow extends StatelessWidget {
  const ConnectorRow({required this.connector, super.key});

  final PartnerConnector connector;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = connector;
    final (text, color) = switch (c.status) {
      PartnerConnectorStatus.available => (
        l10n.connectorFree,
        ZeusColors.statusSuccessText,
      ),
      PartnerConnectorStatus.charging => (
        l10n.partnerStationCharging,
        ZeusColors.actionLink,
      ),
      PartnerConnectorStatus.occupied => (
        l10n.connectorBusy,
        ZeusColors.textSecondary,
      ),
      PartnerConnectorStatus.faulted => (
        l10n.partnerFaulted,
        ZeusColors.statusError,
      ),
      PartnerConnectorStatus.unavailable => (
        l10n.connectorUnavailable,
        ZeusColors.textSecondary,
      ),
      PartnerConnectorStatus.offline => (
        l10n.partnerNoLink,
        ZeusColors.textSecondary,
      ),
    };
    return Row(
      children: [
        Expanded(
          child: Text(
            [
              if (c.number != null) '${c.number}',
              c.type,
              l10n.powerKw(c.powerKw),
            ].join(' · '),
            style: ZeusTextStyles.body.copyWith(
              fontSize: 13,
              color: ZeusColors.textSecondary,
            ),
          ),
        ),
        StatusPill(
          text,
          color: color,
          tint: c.status == PartnerConnectorStatus.charging
              ? const Color(0x2E45E0FF)
              : null,
        ),
      ],
    );
  }
}

/// «Последние сессии · Все» (496:23333).
class StationRecentSessions extends ConsumerWidget {
  const StationRecentSessions({required this.station, super.key});

  final PartnerStation station;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = partnerSessionsProvider(station.id);
    final connectors = {for (final c in station.connectors) c.id: c};
    return PartnerCard(
      title: l10n.partnerRecentSessions,
      trailing: TextLink(
        l10n.partnerAll,
        onTap: () =>
            unawaited(context.push('/partner/stations/${station.id}/sessions')),
      ),
      children: [
        Loaded(
          value: ref.watch(provider),
          onRetry: () => ref.invalidate(provider),
          builder: (page) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              if (page.items.isEmpty)
                Text(l10n.partnerNoSessions, style: ZeusTextStyles.body),
              for (final s in page.items.take(3))
                InfoRow(
                  [
                    l10n.sessionTitle(s),
                    connectors[s.connectorId]?.type ?? '—',
                  ].join(' · '),
                  '${l10n.kwh(s.energyWh)} · ${formatTenge(s.cost)}',
                ),
            ],
          ),
        ),
      ],
    );
  }
}
