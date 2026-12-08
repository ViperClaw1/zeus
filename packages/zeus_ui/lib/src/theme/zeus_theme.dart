import 'package:flutter/material.dart';
import 'package:zeus_ui/src/tokens/zeus_colors.dart';
import 'package:zeus_ui/src/tokens/zeus_text_styles.dart';

/// App-wide Material theme built only from ZEUS tokens.
abstract final class ZeusTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: ZeusColors.brandTeal,
      primary: ZeusColors.textPrimary,
      onPrimary: ZeusColors.surfaceCard,
      secondary: ZeusColors.brandTeal,
      error: ZeusColors.statusError,
      surface: ZeusColors.surfaceCard,
      onSurface: ZeusColors.textPrimary,
    );
    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ZeusColors.surfaceCard,
      fontFamily: ZeusTextStyles.fontFamily,
      package: 'zeus_ui',
      textTheme:
          TextTheme(
            displayLarge: ZeusTextStyles.display,
            headlineLarge: ZeusTextStyles.heading1,
            headlineMedium: ZeusTextStyles.heading2,
            titleLarge: ZeusTextStyles.heading3,
            bodyLarge: ZeusTextStyles.bodyLarge,
            bodyMedium: ZeusTextStyles.body,
            labelLarge: ZeusTextStyles.label,
            bodySmall: ZeusTextStyles.caption,
          ).apply(
            bodyColor: ZeusColors.textPrimary,
            displayColor: ZeusColors.textPrimary,
          ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: ZeusColors.surfaceInput,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }
}
