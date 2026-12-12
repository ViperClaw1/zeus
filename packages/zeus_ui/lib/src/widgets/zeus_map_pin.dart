import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';
import 'package:zeus_ui/src/widgets/zeus_icon.dart';

/// Station pin at street zoom (Figma «EV pin / 3/4 • 120 кВт»): dark pill
/// with the status [color] as border, glow and bolt, a tail and the point.
class ZeusMapPin extends StatelessWidget {
  const ZeusMapPin({
    required this.label,
    this.color = ZeusColors.brandCyan,
    super.key,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        height: 36,
        padding: const EdgeInsets.fromLTRB(10, 10, 13, 10),
        decoration: BoxDecoration(
          color: ZeusColors.textPrimary,
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: color.withAlpha(0x42), blurRadius: 16)],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZeusIcon(ZeusIcons.bolt, size: 17, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: ZeusTextStyles.captionSmall.copyWith(
                fontWeight: FontWeight.w600,
                height: 15 / 11,
                color: ZeusColors.surfaceCard,
              ),
            ),
          ],
        ),
      ),
      // The exported tail (47×31) carries its shadow outside the 29×13 box.
      SizedBox(
        width: 29,
        height: 13,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -9,
              top: -5,
              child: SvgPicture.asset(
                'assets/icons/pin_tail.svg',
                package: 'zeus_ui',
                width: 47,
                height: 31,
              ),
            ),
          ],
        ),
      ),
      Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: ZeusColors.surfaceCard, width: 4),
          boxShadow: const [
            BoxShadow(color: Color(0x2E000000), blurRadius: 16),
          ],
        ),
      ),
    ],
  );
}
