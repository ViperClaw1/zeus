import 'package:flutter/material.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// «Моё местоположение» and zoom ± over the map (Figma «Главная · зум»):
/// right edge, above the nearest-station card and the bottom bar.
class MapControls extends StatelessWidget {
  const MapControls({
    required this.onLocate,
    required this.onZoomIn,
    required this.onZoomOut,
    super.key,
  });

  final VoidCallback onLocate;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) => Positioned(
    right: 16,
    bottom: 250,
    child: Column(
      children: [
        ZeusMapButton(
          icon: Icons.near_me_outlined,
          semanticLabel: AppLocalizations.of(context).myLocation,
          onPressed: onLocate,
        ),
        const SizedBox(height: 8),
        ZeusZoomControl(onZoomIn: onZoomIn, onZoomOut: onZoomOut),
      ],
    ),
  );
}
