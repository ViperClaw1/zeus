import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/failure_message.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/station_sheet.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/stations_map.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';
import 'package:zeus_ui/zeus_ui.dart';

/// Client home: 2GIS map with station pins (docs/specs/stations-map.md).
/// [mapBuilder] is replaced in widget tests: the SDK needs native code.
class StationsMapScreen extends ConsumerWidget {
  const StationsMapScreen({this.mapBuilder = StationsMap.new, super.key});

  final Widget Function({
    required List<Station> stations,
    required ValueChanged<Station> onStationTap,
    Key? key,
  })
  mapBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stations = ref.watch(stationsProvider);
    return Scaffold(
      body: switch (stations) {
        AsyncData(:final value) => mapBuilder(
          stations: value,
          onStationTap: (s) => showModalBottomSheet<void>(
            context: context,
            builder: (_) => StationSheet(station: s),
          ),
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
    );
  }
}
