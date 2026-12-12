import 'package:flutter/material.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// One onboarding page: logo, title and text in normal layout, then the
/// [illustration] drawn in Figma coordinates of a 390×549 box (frame y 295 →
/// bottom) and scaled to the space left. The buttons lie over its bottom,
/// as in the design.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    required this.title,
    required this.text,
    required this.illustration,
    super.key,
  });

  static const designSize = Size(390, 549);

  final String title;
  final String text;
  final Widget illustration;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(26, 23, 26, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ZeusLogo(),
              const SizedBox(height: 36),
              Text(title, style: ZeusTextStyles.display),
              const SizedBox(height: 6),
              Text(
                text,
                style: ZeusTextStyles.bodyLarge.copyWith(
                  color: ZeusColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: FittedBox(
            alignment: Alignment.topCenter,
            child: SizedBox.fromSize(size: designSize, child: illustration),
          ),
        ),
      ],
    ),
  );
}
