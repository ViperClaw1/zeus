import 'package:flutter/material.dart';
import 'package:zeus_admin/app/widgets/form_dialog.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_admin/features/stations/presentation/station_form.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_form_basic.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Коннекторы» and the tariff.
class StationFormConnectors extends StatelessWidget {
  const StationFormConnectors({
    required this.form,
    required this.onChanged,
    super.key,
  });

  final StationForm form;
  final VoidCallback onChanged;

  /// The row's field is still mounted: its controller goes after the frame.
  void _remove(ConnectorForm c) {
    form.connectors.remove(c);
    onChanged();
    WidgetsBinding.instance.addPostFrameCallback((_) => c.power.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final all = form.connectors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        for (final c in all)
          _ConnectorRow(
            key: ObjectKey(c),
            connector: c,
            onChanged: onChanged,
            onRemove: all.length == 1 ? null : () => _remove(c),
          ),
        FieldHint(l.connectorsHint),
        Align(
          alignment: Alignment.centerLeft,
          child: ZeusAdminButton(
            label: l.addConnector,
            icon: ZeusIcons.add,
            type: ZeusAdminButtonType.secondary,
            compact: true,
            onPressed: all.length >= StationDraft.maxConnectors
                ? null
                : () {
                    form.addConnector();
                    onChanged();
                  },
          ),
        ),
        FieldPair(
          LabeledField(
            label: l.pricePerKwhLabel,
            error: errorOf(
              form.price,
              l.opexAmountInvalid,
              ok: parseTenge(form.price.text) != null,
            ),
            child: AdminField(
              key: const Key('station-price'),
              controller: form.price,
              hint: '120',
              formatter: AdminField.amount,
              onChanged: onChanged,
            ),
          ),
          LabeledField(
            label: l.idleFeeLabel,
            error: errorOf(
              form.idleFee,
              l.opexAmountInvalid,
              ok: form.idleFeeReady,
            ),
            child: AdminField(
              key: const Key('station-idle-fee'),
              controller: form.idleFee,
              hint: l.optional,
              formatter: AdminField.amount,
              onChanged: onChanged,
            ),
          ),
        ),
        FieldHint(l.idleFeeHint),
      ],
    );
  }
}

class _ConnectorRow extends StatelessWidget {
  const _ConnectorRow({
    required this.connector,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final ConnectorForm connector;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  /// Type, current and power.
  (Widget, Widget, Widget) _fields(AppLocalizations l) {
    final c = connector;
    return (
      LabeledField(
        label: l.connectorType,
        child: AdminDropdown<ConnectorType>(
          key: ValueKey('connector-type-${c.number}'),
          value: c.type,
          items: [
            for (final t in ConnectorType.values) (value: t, label: t.label),
          ],
          onChanged: (t) {
            c.choose(t);
            onChanged();
          },
        ),
      ),
      LabeledField(
        label: l.connectorCurrent,
        child: AdminDropdown<bool>(
          value: c.dc,
          items: const [
            (value: true, label: 'DC'),
            (value: false, label: 'AC'),
          ],
          onChanged: (dc) {
            c.dc = dc;
            onChanged();
          },
        ),
      ),
      LabeledField(
        label: l.connectorPower,
        error: errorOf(
          c.power,
          l.powerInvalid,
          ok: parsePower(c.power.text) != null,
        ),
        child: AdminField(
          key: ValueKey('connector-power-${c.number}'),
          controller: c.power,
          hint: '120',
          formatter: AdminField.amount,
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (type, current, power) = _fields(l);
    final number = Text(
      l.connectorNo(connector.number),
      style: ZeusTextStyles.label,
    );
    final remove = ZeusAdminIconButton(
      icon: ZeusIcons.trash,
      tooltip: l.delete,
      danger: true,
      onPressed: onRemove,
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 520
          // A phone: the number and ✕ above, the fields one under another.
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  children: [
                    Expanded(child: number),
                    remove,
                  ],
                ),
                type,
                current,
                power,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 38),
                  child: SizedBox(width: 40, child: number),
                ),
                Expanded(flex: 3, child: type),
                Expanded(flex: 2, child: current),
                Expanded(flex: 3, child: power),
                Padding(padding: const EdgeInsets.only(top: 28), child: remove),
              ],
            ),
    );
  }
}
