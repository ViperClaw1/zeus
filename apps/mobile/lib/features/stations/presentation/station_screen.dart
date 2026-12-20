import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/app/widgets/card_back_button.dart';
import 'package:zeus_mobile/app/widgets/station_photos.dart';
import 'package:zeus_mobile/features/stations/data/location_repository.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/geo.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/barrier_sheet.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/connector_grid.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/distance.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_card_parts.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Station card (Figma «Детальная страница», 217:4803; «выбор разъёма»,
/// 217:4885): photos, power and tariff, connectors, route, «Начать зарядку».
/// No barrier sheet (not in the spec: design.md, open questions).
class StationScreen extends ConsumerStatefulWidget {
  const StationScreen({
    required this.id,
    required this.startButton,
    this.connector,
    super.key,
  });

  final String id;

  /// `ocppConnectorId` from a QR sticker: picked if it is free.
  final int? connector;

  /// «Начать зарядку» for the picked connector (`null` — none): built in
  /// `app/`, it combines the wallet and charging features.
  final Widget Function(String? connectorId) startButton;

  @override
  ConsumerState<StationScreen> createState() => _StationScreenState();
}

class _StationScreenState extends ConsumerState<StationScreen> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(stationDetailsProvider(widget.id));
    return Scaffold(
      backgroundColor: ZeusColors.backgroundApp,
      body: SafeArea(
        child: switch (details) {
          AsyncData(:final value) => _Card(
            details: value,
            picked:
                _picked ??
                value.station.connectors
                    .where((c) => c.ocppConnectorId == widget.connector)
                    .firstOrNull
                    ?.id,
            onPick: (c) => setState(() => _picked = c.id),
            startButton: widget.startButton,
          ),
          AsyncError(:final error) => Column(
            children: [
              const _TopBar(),
              Expanded(
                child: ErrorView(
                  message: error is AppFailure
                      ? error.message(l10n)
                      : l10n.errorUnknown,
                  retryLabel: error is NotFoundFailure ? null : l10n.retry,
                  onRetry: () =>
                      ref.invalidate(stationRequestProvider(widget.id)),
                ),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({this.marker});

  final StationMarker? marker;

  @override
  Widget build(BuildContext context) {
    final m = marker;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const CardBackButton(),
          if (m != null) StationStatusPill(marker: m),
        ],
      ),
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card({
    required this.details,
    required this.picked,
    required this.onPick,
    required this.startButton,
  });

  final StationDetails details;
  final String? picked;
  final ValueChanged<StationConnector> onPick;
  final Widget Function(String? connectorId) startButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = details.station;
    final selected = selectedConnector(s, picked);
    final me = ref.watch(myLocationProvider).valueOrNull;
    final distance = me == null
        ? null
        : formatDistance(distanceMeters(me, (lat: s.lat, lon: s.lon)), l10n);
    final where = [?s.address, ?distance].join(' · ');
    return Column(
      children: [
        _TopBar(marker: s.marker),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            children: [
              StationPhotos(urls: details.photos),
              const SizedBox(height: 10),
              _Title(
                number: s.number,
                where: where,
                barrierPhones: details.barrierPhones,
              ),
              const SizedBox(height: 16),
              StationFacts(
                maxPowerKw: s.maxPowerKw,
                pricePerKwh: details.pricePerKwh,
              ),
              const SizedBox(height: 16),
              ConnectorGrid(
                connectors: s.connectors,
                selected: selected,
                onPick: onPick,
              ),
              const SizedBox(height: 16),
              ZeusNavCard(
                icon: const ZeusIcon(ZeusIcons.routing),
                title: l10n.buildRoute,
                subtitle: distance ?? l10n.openIn2gis,
                onTap: () => launchUrl(
                  s.dgisRouteUri,
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: s.online
              ? startButton(selected?.id)
              : ZeusButton(label: l10n.stationUnavailable, onPressed: null),
        ),
      ],
    );
  }
}

/// Number, «address · distance» and the barrier button when there is one.
class _Title extends StatelessWidget {
  const _Title({
    required this.number,
    required this.where,
    required this.barrierPhones,
  });

  final String number;
  final String where;
  final List<String>? barrierPhones;

  @override
  Widget build(BuildContext context) {
    final phones = barrierPhones;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number,
                style: ZeusTextStyles.heading2.copyWith(
                  fontSize: 21,
                  height: 1.3,
                ),
              ),
              if (where.isNotEmpty) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const ZeusIcon(ZeusIcons.location, size: 18),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        where,
                        style: ZeusTextStyles.caption.copyWith(
                          color: ZeusColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (phones != null) ...[
          const SizedBox(width: 8),
          BarrierButton(phones: phones),
        ],
      ],
    );
  }
}
