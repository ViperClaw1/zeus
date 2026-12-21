import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';

/// Right-hand panel over a dimmed page: filters (01.1, 657:17517, `radius`
/// 24) and the station quick view (14, 365:6662). Closes on the dim.
abstract final class ZeusAdminDrawer {
  static Future<T?> show<T>(
    BuildContext context, {
    required double width,
    required Widget child,
    double radius = 0,
  }) => showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: const Color(0x66151616),
    pageBuilder: (context, _, _) => Align(
      alignment: Alignment.centerRight,
      child: Container(
        // A phone: the whole width.
        width: width.clamp(0, MediaQuery.sizeOf(context).width),
        height: double.infinity,
        decoration: BoxDecoration(
          color: ZeusColors.surfaceCard,
          borderRadius: BorderRadius.horizontal(left: Radius.circular(radius)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x29000000),
              offset: Offset(0, 16),
              blurRadius: 40,
            ),
          ],
        ),
        child: Material(type: MaterialType.transparency, child: child),
      ),
    ),
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position: Tween(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
      child: child,
    ),
  );
}

/// Filter chip (657:17524): grey; selected — dark with a cyan ✓.
class ZeusFilterChip extends StatelessWidget {
  const ZeusFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = ZeusTextStyles.body.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.w500,
      height: 17 / 13,
      color: selected ? ZeusColors.surfaceCard : ZeusColors.textPrimary,
    );
    return Material(
      color: selected ? ZeusColors.textPrimary : ZeusColors.surfaceInput,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Text(
                  '✓',
                  style: text.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ZeusColors.brandCyan,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(label, style: text),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Admin / Switch» (379:8486): 44×26, on — cyan, off — grey, white thumb.
class ZeusAdminSwitch extends StatelessWidget {
  const ZeusAdminSwitch({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    child: GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(3),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(
          color: value ? ZeusColors.brandCyan : ZeusColors.borderDefault,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            color: ZeusColors.surfaceCard,
            shape: BoxShape.circle,
          ),
        ),
      ),
    ),
  );
}
