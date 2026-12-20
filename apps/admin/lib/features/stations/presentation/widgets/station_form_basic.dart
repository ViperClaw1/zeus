import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/widgets/form_dialog.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_admin/features/stations/presentation/station_controller.dart';
import 'package:zeus_admin/features/stations/presentation/station_form.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/filter_parts.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// [error] only for a typed text: an empty form isn't red.
String? errorOf(TextEditingController c, String error, {required bool ok}) =>
    ok || c.text.trim().isEmpty ? null : error;

/// Grey line under a field.
class FieldHint extends StatelessWidget {
  const FieldHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: ZeusTextStyles.caption.copyWith(color: ZeusColors.textSecondary),
  );
}

/// Two fields side by side.
class FieldPair extends StatelessWidget {
  const FieldPair(this.left, this.right, {super.key});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      Expanded(child: left),
      Expanded(child: right),
    ],
  );
}

/// «Основное»: number, name, place, owner with the rate, «Вкл».
class StationFormBasic extends StatelessWidget {
  const StationFormBasic({
    required this.form,
    required this.onChanged,
    this.owner,
    super.key,
  });

  final StationForm form;
  final VoidCallback onChanged;

  /// The current partner, in case the list doesn't have them.
  final StationPartner? owner;

  Widget _point(AppLocalizations l) => LabeledField(
    label: l.stationPoint,
    error: errorOf(
      form.point,
      l.stationPointInvalid,
      ok: parseCoordinates(form.point.text) != null,
    ),
    child: AdminField(
      key: const Key('station-point'),
      controller: form.point,
      hint: '43.2380, 76.9450',
      onChanged: onChanged,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        FieldPair(
          LabeledField(
            label: l.stationNo,
            error: errorOf(
              form.no,
              l.stationNoInvalid,
              ok: form.stationNo != null,
            ),
            child: AdminField(
              key: const Key('station-no'),
              controller: form.no,
              hint: '24',
              formatter: FilteringTextInputFormatter.digitsOnly,
              onChanged: onChanged,
            ),
          ),
          LabeledField(
            label: l.stationName,
            child: AdminField(
              key: const Key('station-name'),
              controller: form.name,
              hint: l.stationNameHint,
              formatter: LengthLimitingTextInputFormatter(100),
              onChanged: onChanged,
            ),
          ),
        ),
        LabeledField(
          label: l.stationAddress,
          child: AdminField(
            key: const Key('station-address'),
            controller: form.address,
            hint: l.stationAddressHint,
            formatter: LengthLimitingTextInputFormatter(200),
          ),
        ),
        _point(l),
        FieldPair(
          LabeledField(
            label: l.colOwner,
            child: _OwnerField(form: form, onChanged: onChanged, owner: owner),
          ),
          form.partnerId == null
              ? const SizedBox.shrink()
              : LabeledField(
                  label: '${l.partnerRate}, %',
                  error: errorOf(form.rate, l.rateInvalid, ok: form.rateReady),
                  child: AdminField(
                    key: const Key('station-rate'),
                    controller: form.rate,
                    hint: '50',
                    formatter: AdminField.amount,
                    onChanged: onChanged,
                  ),
                ),
        ),
        FilterSwitchRow(
          title: l.stationOn,
          hint: l.stationActiveText,
          value: form.enabled,
          onChanged: (v) {
            form.enabled = v;
            onChanged();
          },
        ),
      ],
    );
  }
}

/// ZEUS or a partner; without the list — the current one and a retry.
class _OwnerField extends ConsumerWidget {
  const _OwnerField({
    required this.form,
    required this.onChanged,
    required this.owner,
  });

  final StationForm form;
  final VoidCallback onChanged;
  final StationPartner? owner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final async = ref.watch(stationPartnersProvider);
    final partners = async.valueOrNull ?? const <StationPartner>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminDropdown<String?>(
          key: const Key('station-owner'),
          value: form.partnerId,
          items: [
            (value: null, label: 'ZEUS'),
            if (owner case final o? when partners.every((p) => p.id != o.id))
              (value: o.id, label: o.name),
            for (final p in partners) (value: p.id, label: p.name),
          ],
          onChanged: (id) {
            form.partnerId = id;
            onChanged();
          },
        ),
        if (async.hasError && !async.isLoading)
          Row(
            children: [
              Expanded(
                child: Text(
                  l.partnersFailed,
                  style: ZeusTextStyles.caption.copyWith(
                    color: ZeusColors.statusError,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => ref.invalidate(stationPartnersProvider),
                child: Text(l.retry),
              ),
            ],
          ),
      ],
    );
  }
}
