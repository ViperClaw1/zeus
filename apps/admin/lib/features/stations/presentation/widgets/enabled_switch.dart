import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Вкл» (655:17532): `PUT` of the station with another `enabled`, no
/// confirm — it is undone by the same tap and ends no charge in progress.
/// Taps are ignored while the request is in flight; a failure → snackbar.
class EnabledSwitch extends ConsumerWidget {
  const EnabledSwitch({required this.station, super.key});

  final AdminStation station;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(
      togglingProvider.select((ids) => ids.contains(station.id)),
    );
    return ZeusAdminSwitch(
      value: station.live.enabled,
      onChanged: (v) {
        if (!busy) unawaited(_toggle(context, ref, v));
      },
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final pending = ref.read(togglingProvider.notifier);
    pending.state = {...pending.state, station.id};
    try {
      await ref
          .read(stationsProvider.notifier)
          .setEnabled(station.id, enabled: on);
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
    } finally {
      pending.state = {...pending.state}..remove(station.id);
    }
  }
}
