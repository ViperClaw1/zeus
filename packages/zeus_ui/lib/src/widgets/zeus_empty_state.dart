import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// Admin empty state («28 Пустое состояние», 421:13052): 44 px [icon] in a
/// 96 px circle, title, message, [actions] in a row. [success] tints the
/// circle green («Станций с ошибкой нет»), otherwise grey.
class ZeusEmptyState extends StatelessWidget {
  const ZeusEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actions = const [],
    this.success = false,
    super.key,
  });

  final ZeusIcons icon;
  final String title;
  final String message;
  final List<Widget> actions;
  final bool success;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: success
                  ? const Color(0x293DBE7A)
                  : ZeusColors.surfaceInput,
              shape: BoxShape.circle,
            ),
            child: ZeusIcon(
              icon,
              size: 44,
              color: success
                  ? ZeusColors.statusAvailable
                  : ZeusColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Text(title, style: ZeusTextStyles.heading2),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.body.copyWith(
              color: ZeusColors.textSecondary,
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, action) in actions.indexed) ...[
                  if (i > 0) const SizedBox(width: 12),
                  action,
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
