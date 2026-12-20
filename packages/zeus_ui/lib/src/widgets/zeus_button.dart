import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';

/// Figma «ZEUS / Кнопка» types: dark «Основная», white «Светлая», white
/// with a grey border «Обводка» («Отмена»).
enum ZeusButtonType { primary, light, outline }

/// Figma «ZEUS / Кнопка» sizes: «Большая» 52 px, radius 16 (forms, bottom
/// bars); «Средняя» 42 px, radius 14, medium 15 px, no shadow (inside cards,
/// «Начать чат»).
enum ZeusButtonSize { large, medium }

/// Full-width button «ZEUS / Кнопка» (478:4227), see [ZeusButtonSize].
/// `onPressed == null` → disabled; [loading] shows a spinner and blocks taps;
/// [trailing] is the icon right of the label («Далее →»).
class ZeusButton extends StatelessWidget {
  const ZeusButton({
    required this.label,
    required this.onPressed,
    this.type = ZeusButtonType.primary,
    this.size = ZeusButtonSize.large,
    this.trailing,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final ZeusButtonType type;
  final ZeusButtonSize size;
  final Widget? trailing;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final large = size == ZeusButtonSize.large;
    final radius = BorderRadius.circular(large ? 16 : 14);
    final primary = type == ZeusButtonType.primary;
    final enabled = onPressed != null && !loading;
    final icon = trailing;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: primary && enabled && large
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
        height: large ? 52 : 42,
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
            textStyle: large
                ? ZeusTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600)
                : ZeusTextStyles.bodyMedium,
            padding: EdgeInsets.symmetric(horizontal: large ? 20 : 16),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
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
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (icon != null) ...[const SizedBox(width: 8), icon],
                  ],
                ),
        ),
      ),
    );
  }
}
