import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/widgets/form_dialog.dart';
import 'package:zeus_admin/features/stations/presentation/station_form.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_form_basic.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_form_connection.dart';
import 'package:zeus_admin/features/stations/presentation/widgets/station_form_connectors.dart';
import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Новая станция» in three steps (655:14300, 655:15139, 655:16107).
class StationCreateDialog extends ConsumerStatefulWidget {
  const StationCreateDialog({required this.onCreated, super.key});

  /// Gets the id of the new station.
  final ValueChanged<String> onCreated;

  /// The id of the new station; null — cancelled.
  static Future<String?> show(BuildContext context) async {
    String? created;
    await showDialog<void>(
      context: context,
      // A tap outside would lose three steps of typing.
      barrierDismissible: false,
      builder: (_) => StationCreateDialog(onCreated: (id) => created = id),
    );
    return created;
  }

  @override
  ConsumerState<StationCreateDialog> createState() =>
      _StationCreateDialogState();
}

class _StationCreateDialogState extends ConsumerState<StationCreateDialog> {
  final _form = StationForm();
  int _step = 0;

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _create() async => widget.onCreated(
    await ref.read(stationsProvider.notifier).save(null, _form.draft),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    void changed() => setState(() {});
    final titles = [l.stepBasic, l.connectorsTitle, l.stepConnection];
    final last = _step == titles.length - 1;
    final ready = switch (_step) {
      0 => _form.basicReady,
      1 => _form.connectorsReady,
      _ => _form.ready,
    };
    return FormDialog(
      width: 820,
      title: l.newStation,
      subtitle: l.stationStep(_step + 1, titles[_step]),
      submitLabel: last ? l.createStation : l.nextStep(titles[_step + 1]),
      onSubmit: last && ready ? _create : null,
      onNext: !last && ready ? () => setState(() => _step++) : null,
      onBack: _step == 0 ? null : () => setState(() => _step--),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          _Stepper(titles: titles, current: _step),
          switch (_step) {
            0 => StationFormBasic(form: _form, onChanged: changed),
            1 => StationFormConnectors(form: _form, onChanged: changed),
            _ => StationFormConnection(form: _form, onChanged: changed),
          },
        ],
      ),
    );
  }
}

/// The current step is dark, the done ones have a tick.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.titles, required this.current});

  final List<String> titles;
  final int current;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      for (final (i, title) in titles.indexed)
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: i == current
                  ? ZeusColors.textPrimary
                  : ZeusColors.surfaceInput,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              spacing: 10,
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: i <= current
                      ? ZeusColors.brandCyan
                      : ZeusColors.surfaceCard,
                  child: i < current
                      ? const ZeusIcon(
                          ZeusIcons.check,
                          size: 14,
                          color: ZeusColors.textPrimary,
                        )
                      : Text(
                          '${i + 1}',
                          style: ZeusTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: ZeusColors.textPrimary,
                          ),
                        ),
                ),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZeusTextStyles.label.copyWith(
                      color: i == current
                          ? ZeusColors.surfaceCard
                          : ZeusColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}
