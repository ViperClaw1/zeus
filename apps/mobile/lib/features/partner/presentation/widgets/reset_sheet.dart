import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/partner/data/partner_repository.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';
import 'package:zeus_mobile/features/partner/presentation/partner_controllers.dart';
import 'package:zeus_mobile/features/partner/presentation/widgets/partner_item.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

enum _Step { ask, sure, running, done }

/// «Перезагрузить ZEUS #24?» (496:23393): asked twice (spec partner-mode),
/// then the station's answer in the same sheet. The second time the buttons
/// swap places, so a double tap can't confirm both.
class ResetSheet extends ConsumerStatefulWidget {
  const ResetSheet({required this.id, super.key});

  final String id;

  static Future<void> show(BuildContext context, String id) =>
      PartnerSheet.show<void>(
        context,
        (_) => ResetSheet(id: id),
        enableDrag: false,
      );

  @override
  ConsumerState<ResetSheet> createState() => _ResetSheetState();
}

class _ResetSheetState extends ConsumerState<ResetSheet> {
  _Step _step = _Step.ask;
  String? _error;

  @override
  void initState() {
    super.initState();
    // The charges in progress may have changed since the card was opened.
    Future.microtask(() {
      if (mounted) ref.invalidate(partnerStationProvider(widget.id));
    });
  }

  Future<void> _reset(AppLocalizations l10n) async {
    setState(() => _step = _Step.running);
    String? error;
    try {
      error = switch (await ref
          .read(partnerRepositoryProvider)
          .reset(widget.id)) {
        ResetResult.accepted => null,
        ResetResult.rejected => l10n.partnerResetRejected,
        ResetResult.failed => l10n.partnerResetFailed,
      };
    } on AppFailure catch (f) {
      error = f.message(l10n);
    }
    if (!mounted) return;
    ref.invalidate(partnerStationProvider(widget.id));
    setState(() {
      _step = _Step.done;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(partnerStationProvider(widget.id)).valueOrNull?.station;
    final number = s?.number ?? l10n.station;
    final charging = s?.charging ?? 0;
    final error = _error;
    final (title, text) = switch (_step) {
      _Step.ask => (
        l10n.partnerResetTitle(number),
        [
          l10n.partnerResetText,
          if (charging > 0) l10n.partnerResetCharging(charging),
        ].join(' '),
      ),
      _Step.sure => (
        l10n.partnerResetSureTitle,
        charging > 0
            ? l10n.partnerResetSureCharging(charging)
            : l10n.partnerResetSureText(number),
      ),
      _Step.running => (l10n.partnerResetRunning, l10n.partnerResetWait),
      _Step.done when error != null => (l10n.partnerResetNotDone, error),
      _Step.done => (
        l10n.partnerResetDone,
        l10n.partnerResetDoneText(number),
      ),
    };
    return PopScope(
      canPop: _step != _Step.running,
      child: PartnerSheet(
        icon: _icon(),
        title: title,
        text: text,
        actions: _actions(l10n),
      ),
    );
  }

  Widget _icon() => switch (_step) {
    _Step.running => const CircularProgressIndicator(
      color: ZeusColors.brandCyan,
    ),
    _Step.done => ZeusIcon(
      _error == null ? ZeusIcons.check : ZeusIcons.danger,
      size: 30,
      color: ZeusColors.brandCyan,
    ),
    _ => const ZeusIcon(
      ZeusIcons.refresh,
      size: 30,
      color: ZeusColors.brandCyan,
    ),
  };

  List<Widget> _actions(AppLocalizations l10n) {
    void close() => Navigator.of(context).pop();
    return switch (_step) {
      _Step.ask => [
        ZeusButton(
          label: l10n.partnerResetYes,
          trailing: const ZeusIcon(
            ZeusIcons.refresh,
            color: ZeusColors.brandCyan,
          ),
          onPressed: () => setState(() => _step = _Step.sure),
        ),
        ZeusButton(
          label: l10n.cancel,
          type: ZeusButtonType.outline,
          onPressed: close,
        ),
      ],
      _Step.sure => [
        ZeusButton(
          label: l10n.cancel,
          type: ZeusButtonType.outline,
          onPressed: close,
        ),
        ZeusButton(
          label: l10n.partnerResetNow,
          onPressed: () => _reset(l10n),
        ),
      ],
      _Step.running => const [],
      _Step.done => [
        ZeusButton(label: l10n.partnerBackToStation, onPressed: close),
      ],
    };
  }
}
