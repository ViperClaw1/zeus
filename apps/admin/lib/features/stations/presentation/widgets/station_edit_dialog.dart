import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/widgets/form_dialog.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_admin/features/stations/presentation/station_form.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_form_basic.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_form_connection.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_form_connectors.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Редактировать станцию» (653:14649): the whole station in two columns.
class StationEditDialog extends ConsumerStatefulWidget {
  const StationEditDialog({
    required this.station,
    required this.draft,
    super.key,
  });

  final AdminStation station;
  final StationDraft draft;

  static Future<void> show(
    BuildContext context,
    AdminStation station,
    StationDraft draft,
  ) => showDialog(
    context: context,
    builder: (_) => StationEditDialog(station: station, draft: draft),
  );

  @override
  ConsumerState<StationEditDialog> createState() => _StationEditDialogState();
}

class _StationEditDialogState extends ConsumerState<StationEditDialog> {
  late final _form = StationForm(widget.draft);

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.station;
    void changed() => setState(() {});
    final partnerId = widget.draft.partnerId;
    return FormDialog(
      width: 1240,
      title: s.number,
      subtitle: s.address ?? s.name,
      submitLabel: l.save,
      onSubmit: !_form.ready
          ? null
          : () => ref.read(stationsProvider.notifier).save(s.id, _form.draft),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 32,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Text(l.stepBasic, style: ZeusTextStyles.heading3),
                StationFormBasic(
                  form: _form,
                  onChanged: changed,
                  owner: partnerId == null
                      ? null
                      : (id: partnerId, name: s.partnerName ?? l.ownerPartner),
                ),
                Text(l.stepConnection, style: ZeusTextStyles.heading3),
                StationFormConnection(form: _form, onChanged: changed),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Text(l.connectorsTitle, style: ZeusTextStyles.heading3),
                StationFormConnectors(form: _form, onChanged: changed),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
