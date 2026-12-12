import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// «ZEUS ENERGY» logo. Takes the Figma layout box (90×28.5); the exported SVG
/// is larger (the gradient glow) and hangs out of it as in the design.
class ZeusLogo extends StatelessWidget {
  const ZeusLogo({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 90,
    height: 28.5,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -3.43,
          top: -6.1,
          child: SvgPicture.asset(
            'assets/logo/zeus_energy.svg',
            package: 'zeus_ui',
            width: 93.43,
            height: 36.98,
            semanticsLabel: 'ZEUS ENERGY',
          ),
        ),
      ],
    ),
  );
}
