import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/stations/data/location_repository.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/geo.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/station_filter_controller.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/distance.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_search.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_sheet.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/stations_map.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

typedef MapBuilder =
    Widget Function({
      required List<Station> stations,
      required ValueChanged<Station> onStationTap,
      required LatLon? myLocation,
      required Future<LatLon?> Function() onLocate,
      required StationsMapController controller,
      Key? key,
    });

/// Client home (Figma «Главная», 137:16596): the 2GIS map with the logo,
/// balance, search and filter chips, the nearest free station, «Сканировать
/// QR» and profile over it. Lives in `app/` because it combines the stations
/// and wallet features. [mapBuilder] is replaced in widget tests: the SDK
/// needs native code.
class ClientHomeScreen extends ConsumerStatefulWidget {
  const ClientHomeScreen({this.mapBuilder = StationsMap.new, super.key});

  final MapBuilder mapBuilder;

  @override
  ConsumerState<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends ConsumerState<ClientHomeScreen> {
  final _map = StationsMapController();

  void _open(Station s) => showModalBottomSheet<void>(
    context: context,
    builder: (_) => StationSheet(station: s),
  );

  void _pick(Station s) {
    _map.focus(s);
    _open(s);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The chips decide what the map, search and nearest card see.
    final stations = ref.watch(visibleStationsProvider);
    // No permission → no card; the map works without location.
    final me = ref.watch(myLocationProvider).valueOrNull;
    final nearest = me == null
        ? null
        : nearestFree(stations.valueOrNull ?? const [], me);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: switch (stations) {
              AsyncData(:final value) => widget.mapBuilder(
                stations: value,
                onStationTap: _open,
                myLocation: me,
                onLocate: ref.read(myLocationProvider.notifier).locate,
                controller: _map,
              ),
              AsyncError(:final error) => ErrorView(
                message: error is AppFailure
                    ? error.message(l10n)
                    : l10n.errorUnknown,
                retryLabel: l10n.retry,
                onRetry: () => ref.invalidate(stationsProvider),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                children: [
                  _Header(l10n: l10n),
                  const SizedBox(height: 12),
                  StationSearch(onPick: _pick),
                  const Spacer(),
                  if (nearest != null) ...[
                    ZeusNavCard(
                      icon: const ZeusIcon(
                        ZeusIcons.bolt,
                        color: ZeusColors.textPrimary,
                      ),
                      title: l10n.nearestStation,
                      subtitle: l10n.nearestSubtitle(
                        nearest.station.number,
                        formatDistance(nearest.meters, l10n),
                      ),
                      onTap: () => _pick(nearest.station),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _BottomBar(l10n: l10n),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Logo and balance; a wallet error hides the pill, the map stays usable.
class _Header extends ConsumerWidget {
  const _Header({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider).valueOrNull;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(width: 72, child: FittedBox(child: ZeusLogo())),
        if (balance != null)
          ZeusBalancePill(
            amount: formatTenge(balance),
            actionLabel: l10n.topUp,
            onAction: () => context.push('/client/topup'),
          ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: ZeusButton(
          label: l10n.scanQr,
          trailing: const ZeusIcon(
            ZeusIcons.scan,
            color: ZeusColors.brandCyan,
          ),
          // QR scanner — Н5 (charging-session.md).
          onPressed: () => ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.comingSoon))),
        ),
      ),
      const SizedBox(width: 16),
      ZeusRoundButton(
        icon: ZeusIcons.user,
        semanticLabel: l10n.profile,
        onPressed: () => context.push('/client/profile'),
      ),
    ],
  );
}
