import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';

/// Primary full-width button («Кнопка · Далее», 350×52 in Figma).
/// `onPressed == null` → disabled; [loading] shows a spinner and blocks taps.
class ZeusButton extends StatelessWidget {
  const ZeusButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: ZeusColors.textPrimary,
          foregroundColor: ZeusColors.surfaceCard,
          disabledBackgroundColor: ZeusColors.borderDefault,
          disabledForegroundColor: ZeusColors.textSecondary,
          textStyle: ZeusTextStyles.label,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        child: loading
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ZeusColors.textSecondary,
                ),
              )
            : Text(label),
      ),
    );
  }
}
