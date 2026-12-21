import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/app/value_text.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/station_controller.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_parts.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Connectors live, their share of the period and «Разблокировать».
class StationConnectors extends StatelessWidget {
  const StationConnectors({
    required this.station,
    required this.stats,
    super.key,
  });

  final AdminStation station;

  /// Null — not loaded.
  final StationStats? stats;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TitledCard(
      title: l.connectorsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final (i, c) in station.live.connectors.indexed)
            _ConnectorRow(
              station: station,
              connector: c,
              number: c.number ?? i + 1,
              used: stats == null
                  ? null
                  : stats!.connectors[c.id] ?? (sessions: 0, energyWh: 0),
            ),
        ],
      ),
    );
  }
}

class _ConnectorRow extends ConsumerWidget {
  const _ConnectorRow({
    required this.station,
    required this.connector,
    required this.number,
    required this.used,
  });

  final AdminStation station;
  final AdminConnector connector;
  final int number;
  final ({int sessions, int energyWh})? used;

  /// Always confirmed: it may end a charge the page doesn't know about yet.
  /// The server waits up to 40 s for the station.
  Future<void> _unlock(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final confirmed = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.plug,
      title: l.unlockTitle(number),
      message: [
        l.unlockText(station.number),
        if (connector.status == ConnectorStatus.charging) l.unlockCharging,
      ].join(' '),
      confirmLabel: l.unlockConnector,
      cancelLabel: l.cancel,
    );
    if (!confirmed || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final pending = ref.read(unlockingProvider.notifier);
    pending.state = {...pending.state, connector.id};
    String text;
    try {
      text = outcomeText(
        l,
        station.number,
        await ref
            .read(stationsRepositoryProvider)
            .unlock(station.id, connector.id),
        accepted: l.unlockAccepted(station.number),
      );
    } on AppFailure catch (f) {
      text = f.message(l);
    } finally {
      pending.state = {...pending.state}..remove(connector.id);
    }
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = connector;
    final busy = ref.watch(
      unlockingProvider.select((ids) => ids.contains(c.id)),
    );
    final current = switch (c.dc) {
      true => ' · DC',
      false => ' · AC',
      null => '',
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ZeusColors.surfaceInput,
        borderRadius: BorderRadius.circular(14),
      ),
      // Narrow: the status and «Разблокировать» go under the name.
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 200),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  '$number · ${c.type.label} · ${l.powerKw(c.powerKw)}$current',
                  style: ZeusTextStyles.label,
                ),
                if (used case final used?)
                  Text(
                    '${l.sessionsCount(used.sessions)} · '
                    '${l.energy(used.energyWh)}',
                    style: ZeusTextStyles.caption.copyWith(
                      color: ZeusColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ZeusStatusChip(label: c.status.label(l), tone: c.status.tone),
              ZeusAdminButton(
                key: ValueKey('unlock-$number'),
                label: l.unlockConnector,
                type: ZeusAdminButtonType.secondary,
                compact: true,
                onPressed: busy ? null : () => _unlock(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
