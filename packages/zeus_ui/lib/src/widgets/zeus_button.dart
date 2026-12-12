import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';

/// Figma «ZEUS / Кнопка» types: dark «Основная», white «Светлая», white
/// with a grey border «Обводка» («Отмена»).
enum ZeusButtonType { primary, light, outline }

/// Full-width button «ZEUS / Кнопка» (478:4227), 52 px, radius 16.
/// `onPressed == null` → disabled; [loading] shows a spinner and blocks taps;
/// [trailing] is the icon right of the label («Далее →»).
class ZeusButton extends StatelessWidget {
  const ZeusButton({
    required this.label,
    required this.onPressed,
    this.type = ZeusButtonType.primary,
    this.trailing,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ZeusButtonType type;
  final Widget? trailing;
  final bool loading;

  static const _radius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(BuildContext context) {
    final primary = type == ZeusButtonType.primary;
    final enabled = onPressed != null && !loading;
    final icon = trailing;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: primary && enabled
            ? const [
                BoxShadow(
                  color: Color(0x24000000),
                  offset: Offset(0, 8),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: FilledButton(
          onPressed: loading ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: primary
                ? ZeusColors.textPrimary
                : ZeusColors.surfaceCard,
            foregroundColor: primary
                ? ZeusColors.surfaceCard
                : ZeusColors.textPrimary,
            disabledBackgroundColor: ZeusColors.borderDefault,
            disabledForegroundColor: ZeusColors.textSecondary,
            textStyle: ZeusTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: _radius,
              side: type == ZeusButtonType.outline
                  ? const BorderSide(color: ZeusColors.borderDefault)
                  : BorderSide.none,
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
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label),
                    if (icon != null) ...[const SizedBox(width: 8), icon],
                  ],
                ),
        ),
      ),
    );
  }
}
