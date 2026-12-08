import 'package:flutter/painting.dart';

/// Text styles from Figma «ZEUS/Типографика» (node 220:564), font Onest.
/// Line heights are Figma `lineHeight / size`.
abstract final class ZeusTextStyles {
  static const fontFamily = 'Onest';
  static const _package = 'zeus_ui';

  static TextStyle _style(double size, FontWeight weight, double lineHeight) =>
      TextStyle(
        fontFamily: fontFamily,
        package: _package,
        fontSize: size,
        fontWeight: weight,
        height: lineHeight / size,
        letterSpacing: 0,
      );

  static final TextStyle display = _style(36, FontWeight.w500, 40);
  static final TextStyle balance = _style(32, FontWeight.w700, 40);
  static final TextStyle heading1 = _style(24, FontWeight.w700, 34);
  static final TextStyle heading2 = _style(20, FontWeight.w600, 28);
  static final TextStyle heading3 = _style(17, FontWeight.w600, 24);
  static final TextStyle bodyLarge = _style(16, FontWeight.w400, 24);
  static final TextStyle bodyMedium = _style(15, FontWeight.w500, 20);
  static final TextStyle body = _style(14, FontWeight.w400, 20);
  static final TextStyle label = _style(14, FontWeight.w600, 20);
  static final TextStyle caption = _style(12, FontWeight.w400, 18);
  static final TextStyle captionSmall = _style(11, FontWeight.w400, 16);
  static final TextStyle micro = _style(10, FontWeight.w400, 14);
}
