import 'package:flutter/material.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// The screen's error: an icon (no network or a general one), the message
/// and «Повторить». Not found — nothing to retry.
class FailureView extends StatelessWidget {
  const FailureView({required this.error, required this.onRetry, super.key});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = AppFailure.from(error);
    final missing = failure is NotFoundFailure;
    return ErrorView(
      icon: switch (failure) {
        NetworkFailure() => Icons.wifi_off_rounded,
        NotFoundFailure() => Icons.search_off_rounded,
        _ => Icons.error_outline_rounded,
      },
      message: failure.message(l10n),
      retryLabel: missing ? null : l10n.retry,
      onRetry: missing ? null : onRetry,
    );
  }
}
