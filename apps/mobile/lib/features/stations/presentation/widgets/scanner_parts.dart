import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

// Pieces of the QR scanner (Figma «Сканирование QR-кода», 217:5539).

/// The 260 px frame with cyan corners and line, the hint under it.
class ScanFrame extends StatelessWidget {
  const ScanFrame({required this.hint, super.key});

  final String hint;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF3B444A)),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const ZeusIcon(ZeusIcons.scanFrame, size: 262),
              Container(
                width: 232,
                height: 2,
                decoration: BoxDecoration(
                  color: ZeusColors.brandCyan.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.caption.copyWith(
              fontSize: 13,
              color: const Color(0xFFD4DDE1),
            ),
          ),
        ],
      ),
    ),
  );
}

/// White 48 px circle with an icon and a caption («Фонарик», «Галерея»).
class ScannerAction extends StatelessWidget {
  const ScannerAction({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final ZeusIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 80,
    child: Column(
      children: [
        Material(
          color: ZeusColors.surfaceCard,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: 48,
              child: Center(child: ZeusIcon(icon, size: 24)),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: ZeusTextStyles.caption.copyWith(
            height: 16 / 12,
            color: ZeusColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

/// No camera: permission denied → settings, otherwise just say so.
class CameraError extends StatelessWidget {
  const CameraError({required this.denied, super.key});

  final bool denied;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            denied ? l10n.cameraDenied : l10n.cameraUnavailable,
            textAlign: TextAlign.center,
            style: ZeusTextStyles.body.copyWith(color: const Color(0xFFD4DDE1)),
          ),
          if (denied) ...[
            const SizedBox(height: 12),
            ZeusButton(
              label: l10n.openSettings,
              type: ZeusButtonType.light,
              onPressed: Geolocator.openAppSettings,
            ),
          ],
        ],
      ),
    );
  }
}
