import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/reset_button.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/stations_table.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «14 Быстрый просмотр» (365:6662), live from the list by [id]; an offline
/// station gets the «не на связи» banner (29, 415:25864). No today KPIs,
/// model, firmware or last session (no contract fields); «Открыть станцию»
/// comes with the station page (Н9).
class StationQuickView extends ConsumerWidget {
  const StationQuickView({required this.id, super.key});

  final String id;

  static Future<void> show(BuildContext context, String id) =>
      ZeusAdminDrawer.show(
        context,
        width: 560,
        child: StationQuickView(id: id),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(
      stationsProvider.select(
        (all) => all.valueOrNull?.where((s) => s.id == id).firstOrNull,
      ),
    );
    if (s == null) return const SizedBox.shrink();
    final state = s.state;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          _Header(station: s),
          if (state == StationState.offline) _OfflineBanner(number: s.number),
          Wrap(
            spacing: 8,
            children: [
              ZeusStatusChip(
                label: state == StationState.charging
                    ? l.chargingOf(s.chargingCount, s.live.totalConnectors)
                    : state.label(l),
                tone: state.tone,
              ),
              if (s.live.online)
                ZeusStatusChip(label: l.linkOk, tone: ZeusStatusTone.online),
            ],
          ),
          Expanded(
            child: ListView(
              children: [
                Text(l.connectorsTitle, style: ZeusTextStyles.heading3),
                for (final (i, c) in s.live.connectors.indexed)
                  _ConnectorTile(number: c.number ?? i + 1, connector: c),
                const SizedBox(height: 18),
                Text(l.infoTitle, style: ZeusTextStyles.heading3),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.colTariff,
                        style: ZeusTextStyles.body.copyWith(
                          color: ZeusColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      l.tariffPerKwh(
                        formatTenge(s.pricePerKwh, withTiyn: true),
                      ),
                      style: ZeusTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
          ResetButton(station: s, compact: false),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.station});

  final AdminStation station;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = station;
    final top = s.live.connectors.fold<AdminConnector?>(
      null,
      (best, c) => best == null || c.powerKw > best.powerKw ? c : best,
    );
    final current = switch (top?.dc) {
      true => 'DC ',
      false => 'AC ',
      null => '',
    };
    return Row(
      spacing: 12,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: ZeusColors.textPrimary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const ZeusIcon(
            ZeusIcons.flash,
            size: 24,
            color: ZeusColors.brandCyan,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.number, style: ZeusTextStyles.heading1),
              Text(
                [
                  s.address ?? s.name,
                  '$current${l.powerKw(s.maxPowerKw)}',
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ZeusTextStyles.body.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        ZeusAdminIconButton(
          icon: ZeusIcons.closeCircle,
          tooltip: l.close,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

extension on ConnectorStatus {
  String label(AppLocalizations l) => switch (this) {
    ConnectorStatus.available => l.connAvailable,
    ConnectorStatus.occupied => l.connOccupied,
    ConnectorStatus.charging => l.connCharging,
    ConnectorStatus.faulted => l.connFaulted,
    ConnectorStatus.unavailable => l.connUnavailable,
    ConnectorStatus.offline => l.connOffline,
  };

  ZeusStatusTone get tone => switch (this) {
    ConnectorStatus.available => ZeusStatusTone.online,
    ConnectorStatus.charging => ZeusStatusTone.charging,
    ConnectorStatus.faulted => ZeusStatusTone.error,
    ConnectorStatus.occupied ||
    ConnectorStatus.unavailable ||
    ConnectorStatus.offline => ZeusStatusTone.offline,
  };
}

/// «1 · CCS2 · 120 кВт» and its status (365:6701).
class _ConnectorTile extends StatelessWidget {
  const _ConnectorTile({required this.number, required this.connector});

  final int number;
  final AdminConnector connector;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = connector;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$number · ${c.type.label} · ${l.powerKw(c.powerKw)}',
              style: ZeusTextStyles.label,
            ),
          ),
          ZeusStatusChip(label: c.status.label(l), tone: c.status.tone),
        ],
      ),
    );
  }
}

/// «ZEUS #24 не на связи» (415:25864) without «Проверить связь» (no such
/// command) and the last-data time (not in the contract).
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        border: Border.all(color: ZeusColors.statusError, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        spacing: 16,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0x1FD64545),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const ZeusIcon(
              ZeusIcons.danger,
              size: 26,
              color: ZeusColors.statusError,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(l.offlineTitle(number), style: ZeusTextStyles.heading3),
                Text(
                  l.offlineText,
                  style: ZeusTextStyles.body.copyWith(
                    color: ZeusColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
