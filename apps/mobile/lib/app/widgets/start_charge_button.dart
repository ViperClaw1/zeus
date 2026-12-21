import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/app/push/push_controller.dart';
import 'package:zeus_mobile/features/charging/presentation/start_session_controller.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Начать зарядку» on the station card and after a stop on a low balance or
/// a lost station: always a new session, at once, with no limit to pick
/// (charging-session.md, 2026-12-19).
class StartChargeButton extends ConsumerWidget {
  const StartChargeButton({required this.connectorId, super.key});

  /// `null` — no connector picked: disabled.
  final String? connectorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(startSessionProvider, (_, next) {
      if (next.valueOrNull != null) {
        ref.read(pushControllerProvider).askPermission();
      }
      _onStart(context, next);
    });
    final id = connectorId;
    return ZeusButton(
      // No connector yet: say what to do instead of a silent grey button.
      label: id == null ? l10n.pickConnector : l10n.startCharging,
      loading: ref.watch(startSessionProvider).isLoading,
      // «Кнопка · Начать зарядку» (479:4273): a cyan bolt.
      trailing: id == null
          ? null
          : const ZeusIcon(ZeusIcons.bolt, color: ZeusColors.brandCyan),
      onPressed: id == null
          ? null
          : () => ref.read(startSessionProvider.notifier).start(id),
    );
  }

  void _onStart(BuildContext context, AsyncValue<String?> next) {
    final l10n = AppLocalizations.of(context);
    switch (next) {
      case AsyncData(value: final id?):
        // Replaces the screen: the next start gets a new idempotency key.
        context.pushReplacement('/client/session/$id');
      case AsyncError(error: InsufficientFundsFailure()):
        _insufficientFunds(context, l10n);
      case AsyncError(:final error):
        final message = error is AppFailure
            ? error.message(l10n)
            : l10n.errorUnknown;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      default:
    }
  }

  void _insufficientFunds(BuildContext context, AppLocalizations l10n) =>
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l10n.errorInsufficientFunds),
          content: Text(l10n.insufficientFundsHint),
          actions: [
            TextButton(
              onPressed: () => dialog.pop(),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                dialog.pop();
                context.push('/client/topup');
              },
              child: Text(l10n.topUp),
            ),
          ],
        ),
      );
}
