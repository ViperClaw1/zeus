import 'package:flutter/widgets.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';

/// Page indicator from the onboarding: the current page is a 53×6 bar, the
/// others are 6 px dots, 8 px apart.
class ZeusPageDots extends StatelessWidget {
  const ZeusPageDots({required this.count, required this.index, super.key});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < count; i++)
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.only(left: i == 0 ? 0 : 8),
          width: i == index ? 53 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: i == index ? ZeusColors.textMuted : ZeusColors.surfaceCard,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
    ],
  );
}
