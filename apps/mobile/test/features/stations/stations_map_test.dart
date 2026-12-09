import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/stations_map_screen.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

Station station({bool online = true, int free = 1}) => Station(
  id: 's1',
  number: 'ZEUS #24',
  name: 'Манаса',
  address: 'пр. Манаса, 101',
  lat: 43.23,
  lon: 76.9,
  online: online,
  maxPowerKw: 60,
  availableConnectors: free,
  totalConnectors: 2,
);

class FakeStationsRepository implements StationsRepository {
  final results = <Object>[];

  @override
  Future<List<Station>> list() async {
    final next = results.removeAt(0);
    if (next is AppFailure) throw next;
    return next as List<Station>;
  }
}

/// Stands in for the SDK map: lists stations as tappable texts.
Widget fakeMap({
  required List<Station> stations,
  required ValueChanged<Station> onStationTap,
  Key? key,
}) => Column(
  key: key,
  children: [
    for (final s in stations)
      TextButton(onPressed: () => onStationTap(s), child: Text(s.number)),
  ],
);

void main() {
  group('StationMarker', () {
    test('offline wins, then free connectors decide', () {
      expect(station(online: false).marker, StationMarker.offline);
      expect(station().marker, StationMarker.available);
      expect(station(free: 0).marker, StationMarker.busy);
    });

    test('2GIS route goes to the station from my location', () {
      expect(
        station().dgisRouteUri.toString(),
        'https://2gis.kz/almaty/directions/points/%7C76.9%2C43.23',
      );
    });
  });

  testWidgets('error → retry → map; pin tap opens the station sheet', (
    tester,
  ) async {
    final repo = FakeStationsRepository()
      ..results.addAll([
        const NetworkFailure(),
        [station()],
      ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [stationsRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
          locale: Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StationsMapScreen(mapBuilder: fakeMap),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Нет подключения к интернету'), findsOneWidget);

    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ZEUS #24'));
    await tester.pumpAndSettle();
    expect(find.text('Свободно 1 из 2 · до 60 кВт'), findsOneWidget);
    expect(find.text('Открыть в 2ГИС'), findsOneWidget);
  });
}
