import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';

import 'fixtures.dart';

void main() {
  group('StationMarker', () {
    test('offline wins, then free connectors decide', () {
      expect(station(online: false).marker, StationMarker.offline);
      expect(station().marker, StationMarker.available);
      expect(
        station(
          connectors: [connector(status: ConnectorStatus.charging)],
        ).marker,
        StationMarker.busy,
      );
    });

    test('2GIS route goes to the station from my location', () {
      expect(
        station().dgisRouteUri.toString(),
        'https://2gis.kz/almaty/directions/points/%7C76.9%2C43.23',
      );
    });
  });
}
