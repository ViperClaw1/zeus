import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_admin/app/admin_shell.dart';
import 'package:zeus_admin/app/failure_message.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/enabled_switch.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/reset_button.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_edit_dialog.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/stations_table.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Back, status, «Вкл», «Редактировать», «Перезагрузить» (655:17599).
class StationToolbar extends StatelessWidget {
  const StationToolbar({required this.station, super.key});

  final AdminStation station;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = station;
    final state = s.state;
    return Row(
      spacing: 12,
      children: [
        ZeusAdminIconButton(
          icon: ZeusIcons.arrowLeft,
          tooltip: l.backToStations,
          onPressed: () => context.go(AdminSection.stations.path),
        ),
        ZeusStatusChip(
          label: state == StationState.charging
              ? l.chargingOf(s.chargingCount, s.live.totalConnectors)
              : state.label(l),
          tone: state.tone,
        ),
        // Wraps on a narrow window.
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                s.live.enabled ? l.stationOn : l.stationOff,
                style: ZeusTextStyles.label,
              ),
              EnabledSwitch(station: s),
              _EditButton(station: s),
              ResetButton(station: s, compact: false),
            ],
          ),
        ),
      ],
    );
  }
}

/// The form starts from a fresh station, not from the list.
class _EditButton extends ConsumerStatefulWidget {
  const _EditButton({required this.station});

  final AdminStation station;

  @override
  ConsumerState<_EditButton> createState() => _EditButtonState();
}

class _EditButtonState extends ConsumerState<_EditButton> {
  bool _loading = false;

  Future<void> _open() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _loading = true);
    try {
      final draft = await ref
          .read(stationsRepositoryProvider)
          .draft(widget.station.id);
      if (!mounted) return;
      setState(() => _loading = false);
      await StationEditDialog.show(context, widget.station, draft);
    } on AppFailure catch (f) {
      messenger.showSnackBar(SnackBar(content: Text(f.message(l))));
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => ZeusAdminButton(
    label: AppLocalizations.of(context).edit,
    icon: ZeusIcons.edit,
    type: ZeusAdminButtonType.secondary,
    onPressed: _loading ? null : _open,
  );
}
