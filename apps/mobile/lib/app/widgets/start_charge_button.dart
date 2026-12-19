import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/charging/presentation/start_session_controller.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Начать зарядку» on the station card, «Продолжить зарядку» after a stop
/// on a low balance: starts at once, with no limit to
/// pick (charging-session.md, 2026-12-19). Combines wallet and charging.
class StartChargeButton extends ConsumerWidget {
  const StartChargeButton({required this.connectorId, this.label, super.key});

  /// `null` — no connector picked: disabled.
  final String? connectorId;

  /// «Начать зарядку» by default.
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(startSessionProvider, (_, next) => _onStart(context, next));
    final id = connectorId;
    return ZeusButton(
      label: label ?? l10n.startCharging,
      loading: ref.watch(startSessionProvider).isLoading,
      // «Кнопка · Начать зарядку» (479:4273): a cyan bolt.
      trailing: const ZeusIcon(ZeusIcons.bolt, color: ZeusColors.brandCyan),
      onPressed: id == null
          ? null
          : () => ref
                .read(startSessionProvider.notifier)
                .start(id, ref.read(walletRepositoryProvider).spendable),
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
