import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Short station card on pin tap. The full card (connectors, tariff, photos)
/// comes with `GET /stations/{id}`.
class StationSheet extends StatelessWidget {
  const StationSheet({required this.station, super.key});

  final Station station;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = station;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s.number} · ${s.name}', style: ZeusTextStyles.heading3),
            if (s.address case final address?) ...[
              const SizedBox(height: 4),
              Text(address, style: ZeusTextStyles.bodyLarge),
            ],
            const SizedBox(height: 12),
            Text(
              s.marker == StationMarker.offline
                  ? l10n.stationOffline
                  : l10n.stationAvailability(
                      s.availableConnectors,
                      s.totalConnectors,
                      s.maxPowerKw,
                    ),
              style: ZeusTextStyles.bodyLarge.copyWith(
                color: ZeusColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ZeusButton(
              label: l10n.openIn2gis,
              onPressed: () => launchUrl(
                s.dgisRouteUri,
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
