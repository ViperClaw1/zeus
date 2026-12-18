import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Перезагрузить» → a fresh `GET` for the charges in progress → confirm
/// (13, 365:6115) → `POST .../reset` → snackbar with the station's answer.
/// Red on a station in error; disabled while its reset is in flight (the
/// server waits up to 40 s). [compact] — the 40 px table-row size.
class ResetButton extends ConsumerWidget {
  const ResetButton({required this.station, this.compact = true, super.key});

  final AdminStation station;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final busy = ref.watch(
      resettingProvider.select((ids) => ids.contains(station.id)),
    );
    return ZeusAdminButton(
      label: l.reset,
      icon: ZeusIcons.refresh,
      compact: compact,
      type: station.state == StationState.error
          ? ZeusAdminButtonType.danger
          : ZeusAdminButtonType.secondary,
      onPressed: busy ? null : () => _reset(context, ref, l),
    );
  }

  Future<void> _reset(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l,
  ) async {
    final pending = ref.read(resettingProvider.notifier);
    pending.state = {...pending.state, station.id};
    var charges = station.activeCharges;
    try {
      // WS events don't carry sessions: re-read so a charge started since
      // the list loaded is not missed. A failure keeps the row's.
      charges = (await ref.read(stationsRepositoryProvider).get(station.id))
          .activeCharges;
    } on AppFailure {
      // The row's charges.
    } finally {
      pending.state = {...pending.state}..remove(station.id);
    }
    if (!context.mounted) return;
    final now = DateTime.now();
    String detail(ActiveCharge c) {
      // Clock skew can make a fresh start look a little in the future.
      final m = now.difference(c.startedAt).inMinutes;
      final min = m < 0 ? 0 : m;
      return c.connector == null
          ? l.chargeMinutes(min)
          : l.chargeOnConnector(c.connector!, min);
    }

    final confirmed = await ZeusConfirmDialog.show(
      context,
      icon: ZeusIcons.refresh,
      title: l.resetTitle(station.number),
      message: [
        l.resetText,
        if (charges.isNotEmpty)
          l.resetCharging(charges.length, charges.map(detail).join('; ')),
      ].join(' '),
      confirmLabel: l.reset,
      cancelLabel: l.cancel,
    );
    if (!confirmed || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    pending.state = {...pending.state, station.id};
    String text;
    try {
      final o = await ref.read(stationsRepositoryProvider).reset(station.id);
      text = switch (o.result) {
        CommandResult.accepted => l.resetAccepted(station.number),
        CommandResult.rejected => l.resetRejected(
          station.number,
          o.reason ?? '—',
        ),
        CommandResult.failed => l.resetFailed(station.number),
      };
    } on AppFailure catch (f) {
      text = f.message(l);
    } finally {
      pending.state = {...pending.state}..remove(station.id);
    }
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }
}
