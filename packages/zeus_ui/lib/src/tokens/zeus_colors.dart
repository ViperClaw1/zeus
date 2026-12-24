import 'package:flutter/painting.dart';

/// Colour tokens from Figma «UI kit · Цвета» (node 220:560). Names mirror the
/// Figma variables: `text/primary` → [textPrimary].
abstract final class ZeusColors {
  static const textPrimary = Color(0xFF151616);
  static const textSecondary = Color(0xFF66717A);
  static const textMuted = Color(0xFF94A5B0);

  static const backgroundApp = Color(0xFFEEEEEE);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceInput = Color(0xFFF5F7F8);
  static const borderDefault = Color(0xFFDADADA);

  static const brandCyan = Color(0xFF45E0FF);
  static const brandTeal = Color(0xFF00B9AA);
  static const actionLink = Color(0xFF2F6FE4);

  static const statusAvailable = Color(0xFF3DBE7A);
  static const statusError = Color(0xFFD64545);
  static const statusEnergy = Color(0xFFF2C94C);
  static const statusSuccessText = Color(0xFF007D64);

  // Support chat (219:7686): quick replies (`color/elevated`), time on a dark
  // bubble, the «нет подключения» banner.
  static const surfaceElevated = Color(0xFF172A36);
  static const textOnDarkMuted = Color(0xFFBEC5C8);
  static const warningSurface = Color(0xFFFFF4DF);
  static const warningText = Color(0xFF79530D);

  // Cameras (346:3187, 419:11835): full-screen page, player, controls; a
  // button on a grid tile; a plate under text over the picture.
  static const videoBackground = Color(0xFF0B0E10);
  static const videoSurface = Color(0xFF1B2024);
  static const videoControl = Color(0xFF22282C);
  static const videoTileControl = Color(0xFF2A2E31);
  static const videoPlate = Color(0x80000000);

  // Map pins (Figma «Карта / Пин», 649:1447).
  static const pinBusy = Color(0xFFF2A93B);
  static const pinOffline = Color(0xFFA3ABAE);
}
