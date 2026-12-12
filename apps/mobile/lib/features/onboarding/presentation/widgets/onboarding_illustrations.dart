import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

// Positions are Figma frame coordinates minus the illustration top (y 295),
// see OnboardingSlide.designSize. Pictures: assets/onboarding (Figma 68:67).

/// Slide 1: car at the charger (frame «1»).
class CarIllustration extends StatelessWidget {
  const CarIllustration({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: -19,
        top: 30,
        width: 539,
        height: 402.5,
        child: Image.asset('assets/onboarding/car.png', fit: BoxFit.cover),
      ),
    ],
  );
}

/// Slide 2: map with station pins and the nearest station (frame «82»).
class MapIllustration extends StatelessWidget {
  const MapIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget pin(double left, double top, int free) => Positioned(
      left: left,
      top: top,
      width: 116,
      // Fits in Onest; scales down rather than overflow with wider fonts.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: ZeusMapPin(label: l10n.pinLabel(free, 4, 120)),
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -14,
          top: 0,
          width: 414,
          height: 545.4,
          child: Image.asset(
            'assets/onboarding/map.png',
            fit: BoxFit.cover,
            alignment: Alignment.bottomCenter,
          ),
        ),
        // The exported pin (80×93) carries its shadow around the 50×63 shape.
        Positioned(
          left: 155,
          top: 84,
          child: SvgPicture.asset(
            'assets/onboarding/map_pin.svg',
            width: 80,
            height: 93,
          ),
        ),
        pin(27, 54, 2),
        pin(258, 26, 2),
        pin(61, 222, 4),
        Positioned(
          left: 27,
          top: 300,
          width: 347,
          child: ZeusNavCard(
            icon: const ZeusIcon(
              ZeusIcons.power,
              color: ZeusColors.brandCyan,
            ),
            title: l10n.onboardingDemoStation,
            subtitle: l10n.onboardingDemoRoute,
          ),
        ),
      ],
    );
  }
}
