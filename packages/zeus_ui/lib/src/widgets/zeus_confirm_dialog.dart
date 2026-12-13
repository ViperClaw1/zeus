import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// «Admin / Confirm dialog» (359:4096): 480 px, radius 28, icon tile, title,
/// message, «Отмена» and the confirm button. [danger] → red icon and button
/// (deletion). Every destructive admin action goes through it.
class ZeusConfirmDialog extends StatelessWidget {
  const ZeusConfirmDialog({
    required this.icon,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    this.danger = false,
    super.key,
  });

  final ZeusIcons icon;
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool danger;

  /// Shows the dialog; `true` only when the user confirmed.
  static Future<bool> show(
    BuildContext context, {
    required ZeusIcons icon,
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
    bool danger = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ZeusConfirmDialog(
        icon: icon,
        title: title,
        message: message,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        danger: danger,
      ),
    );
    return confirmed ?? false;
  }

  static ButtonStyle _button(Color background, Color foreground) =>
      FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: const Size(0, 50),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: ZeusTextStyles.label,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: ZeusColors.surfaceCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SizedBox(
        width: 480,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: danger
                      ? const Color(0x1FD64545)
                      : ZeusColors.textPrimary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ZeusIcon(
                  icon,
                  size: 28,
                  color: danger ? ZeusColors.statusError : ZeusColors.brandCyan,
                ),
              ),
              const SizedBox(height: 20),
              Text(title, style: ZeusTextStyles.heading2),
              const SizedBox(height: 8),
              Text(
                message,
                style: ZeusTextStyles.body.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      style: _button(
                        ZeusColors.surfaceInput,
                        ZeusColors.textPrimary,
                      ),
                      child: Text(cancelLabel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: _button(
                        danger
                            ? ZeusColors.statusError
                            : ZeusColors.textPrimary,
                        ZeusColors.surfaceCard,
                      ),
                      child: Text(confirmLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
