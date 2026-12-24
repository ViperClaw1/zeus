import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_button.dart';

/// Full-screen error state. The app maps `AppFailure` to a localized
/// [message]; zeus_ui stays free of domain types.
class ErrorView extends StatelessWidget {
  const ErrorView({
    required this.message,
    this.retryLabel,
    this.onRetry,
    this.icon,
    super.key,
  });

  final String message;
  final String? retryLabel;
  final VoidCallback? onRetry;

  /// Above the message, e.g. «no network».
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    final label = retryLabel;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final i?) ...[
              Icon(i, size: 48, color: ZeusColors.textSecondary),
              const SizedBox(height: 12),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: ZeusTextStyles.bodyLarge.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
            if (retry != null && label != null) ...[
              const SizedBox(height: 16),
              ZeusButton(label: label, onPressed: retry),
            ],
          ],
        ),
      ),
    );
  }
}
