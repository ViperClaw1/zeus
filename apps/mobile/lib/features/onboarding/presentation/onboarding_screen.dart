import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/onboarding/presentation/onboarding_controller.dart';
import 'package:zeus_mobile/features/onboarding/presentation/widgets/charge_stats_illustration.dart';
import 'package:zeus_mobile/features/onboarding/presentation/widgets/onboarding_illustrations.dart';
import 'package:zeus_mobile/features/onboarding/presentation/widgets/onboarding_slide.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Three slides before the first login (Figma «Онбординг», 68:67; the
/// logo-only frame is the native launch screen). «Пропустить» and «Начать»
/// mark it seen; the router then moves to `/login`.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _count = 3;

  final _pages = PageController();
  int _index = 0;

  bool get _last => _index == _count - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _finish() =>
      unawaited(ref.read(onboardingSeenProvider.notifier).complete());

  void _next() => unawaited(
    _pages.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    ),
  );

  /// The Android three-button bar fills its inset edge to edge, so the
  /// buttons need a gap above it; the gesture handle and the iOS home
  /// indicator already leave one. Three-button mode has no side back-gesture
  /// insets.
  static double _bottomGap(BuildContext context) {
    final media = MediaQuery.of(context);
    final threeButtonBar =
        defaultTargetPlatform == TargetPlatform.android &&
        media.viewPadding.bottom > 0 &&
        media.systemGestureInsets.left == 0;
    return threeButtonBar ? media.viewPadding.bottom + 18 : 18;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: ZeusColors.backgroundApp,
      body: Stack(
        children: [
          PageView(
            controller: _pages,
            onPageChanged: (i) => setState(() => _index = i),
            children: [
              OnboardingSlide(
                title: l10n.onboarding1Title,
                text: l10n.onboarding1Text,
                illustration: const CarIllustration(),
              ),
              OnboardingSlide(
                title: l10n.onboarding2Title,
                text: l10n.onboarding2Text,
                illustration: const MapIllustration(),
              ),
              OnboardingSlide(
                title: l10n.onboarding3Title,
                text: l10n.onboarding3Text,
                illustration: const ChargeStatsIllustration(),
              ),
            ],
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              minimum: EdgeInsets.fromLTRB(26, 0, 26, _bottomGap(context)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZeusPageDots(count: _count, index: _index),
                  const SizedBox(height: 24),
                  ZeusButton(
                    label: _last ? l10n.onboardingStart : l10n.next,
                    trailing: const ZeusIcon(ZeusIcons.arrowRight),
                    onPressed: _last ? _finish : _next,
                  ),
                  const SizedBox(height: 8),
                  // Kept in layout on the last slide: «Начать» stays where
                  // «Далее» was (Figma).
                  Visibility(
                    visible: !_last,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: ZeusButton(
                      label: l10n.onboardingSkip,
                      type: ZeusButtonType.light,
                      onPressed: _finish,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
