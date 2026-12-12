import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_mobile/features/stations/domain/geo.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/presentation/widgets/distance.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

import 'fixtures.dart';

void main() {
  test('haversine: 0.01° of latitude ≈ 1112 m; Almaty → Astana ≈ 970 km', () {
    const a = (lat: 43.23, lon: 76.9);
    expect(distanceMeters(a, a), 0);
    expect(distanceMeters(a, (lat: 43.24, lon: 76.9)), closeTo(1112, 2));
    expect(
      distanceMeters(a, (lat: 51.17, lon: 71.45)),
      closeTo(970000, 15000),
    );
  });

  test('nearest skips busy and offline stations', () {
    const me = (lat: 43.23, lon: 76.9);
    final busy = station(
      id: 'busy',
      connectors: [connector(status: ConnectorStatus.charging)],
    );
    final offline = station(id: 'off', online: false);
    expect(nearestFree([busy, offline], me), isNull);
    final found = nearestFree([busy, offline, station(id: 'free')], me)!;
    expect(found.station.id, 'free');
    expect(found.meters, 0);
  });

  test('distance text: metres to 10, then kilometres', () {
    final ru = lookupAppLocalizations(const Locale('ru'));
    expect(formatDistance(497, ru), '500 м');
    expect(formatDistance(1234, ru), '1.2 км');
  });
}
