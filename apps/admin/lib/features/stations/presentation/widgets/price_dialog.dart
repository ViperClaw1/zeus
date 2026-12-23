import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/widgets/form_dialog.dart';
import 'package:zeus_admin/app/widgets/panel_parts.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// One price per kWh for [stations] (`POST /admin/tariffs`, all or nothing).
class PriceDialog extends ConsumerStatefulWidget {
  const PriceDialog({required this.stations, super.key});

  final List<AdminStation> stations;

  static Future<void> show(BuildContext context, List<AdminStation> stations) =>
      showDialog(
        context: context,
        builder: (_) => PriceDialog(stations: stations),
      );

  @override
  ConsumerState<PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends ConsumerState<PriceDialog> {
  late final _price = TextEditingController(
    // One price among them — a start; several — empty.
    text: switch ({for (final s in widget.stations) s.pricePerKwh}) {
      final p when p.length == 1 => _plain(p.first),
      _ => '',
    },
  );

  /// 1950 → «19,50», 1900 → «19».
  static String _plain(int tiyn) => tiyn % 100 == 0
      ? '${tiyn ~/ 100}'
      : '${tiyn ~/ 100},${(tiyn % 100).toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final price = parseTenge(_price.text);
    final s = widget.stations;
    return FormDialog(
      width: 520,
      title: l.priceTitle,
      subtitle:
          '${l.stationsCount(s.length)}: '
          '${s.map((e) => e.number).join(', ')}',
      submitLabel: l.apply,
      onSubmit: price == null
          ? null
          : () async {
              await ref.read(stationsProvider.notifier).setPrice({
                for (final e in s) e.id,
              }, price);
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(l.priceChanged)));
              }
            },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          LabeledField(
            label: l.priceLabel,
            child: AdminField(
              key: const Key('price'),
              controller: _price,
              hint: l.priceHint,
              formatter: AdminField.amount,
              onChanged: () => setState(() {}),
            ),
          ),
          Text(
            l.priceNote,
            style: ZeusTextStyles.caption.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
