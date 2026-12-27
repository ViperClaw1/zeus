import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// `SafeArea.minimum` bottom for controls floating at the bottom edge.
/// The Android three-button bar fills its inset edge to edge, so [gap] goes
/// on top of it; the gesture handle and the iOS home indicator already leave
/// one. Three-button mode has no side back-gesture insets.
double bottomGap(BuildContext context, double gap) {
  final media = MediaQuery.of(context);
  final threeButtonBar =
      defaultTargetPlatform == TargetPlatform.android &&
      media.viewPadding.bottom > 0 &&
      media.systemGestureInsets.left == 0;
  return threeButtonBar ? media.viewPadding.bottom + gap : gap;
}
