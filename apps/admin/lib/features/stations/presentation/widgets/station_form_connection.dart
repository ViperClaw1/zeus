import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zeus_admin/app/widgets/form_dialog.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_admin/features/stations/presentation/station_form.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/filter_parts.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_form_basic.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';

/// «Подключение»: the id in the CSMS and the barrier.
class StationFormConnection extends StatelessWidget {
  const StationFormConnection({
    required this.form,
    required this.onChanged,
    super.key,
  });

  final StationForm form;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        LabeledField(
          label: l.stationOcppId,
          error: errorOf(
            form.ocppId,
            l.ocppIdInvalid,
            ok: isOcppId(form.ocppId.text.trim()),
          ),
          child: AdminField(
            key: const Key('station-ocpp'),
            controller: form.ocppId,
            hint: 'ZEUS-024',
            formatter: LengthLimitingTextInputFormatter(48),
            onChanged: onChanged,
          ),
        ),
        FieldHint(l.ocppIdHint),
        FilterSwitchRow(
          title: l.filterBarrier,
          hint: l.filterBarrierHint,
          value: form.barrier,
          onChanged: (v) {
            form.barrier = v;
            onChanged();
          },
        ),
        if (form.barrier) ...[
          LabeledField(
            label: l.barrierPhonesLabel,
            error: errorOf(
              form.phones,
              l.barrierPhonesInvalid,
              ok: form.phonesReady,
            ),
            child: AdminField(
              key: const Key('station-phones'),
              controller: form.phones,
              hint: '+7 700 123 45 67',
              onChanged: onChanged,
            ),
          ),
          FieldHint(l.barrierPhonesHint),
        ],
      ],
    );
  }
}
