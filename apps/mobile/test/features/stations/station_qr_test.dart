import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/domain/station_qr.dart';

import 'fixtures.dart';

void main() {
  const id = '3f2b8c1e-9a4d-4e6f-8b7a-1c2d3e4f5a6b';

  test('station QR with and without a connector', () {
    expect(parseStationQr('https://zeus.kz/s/$id'), (
      stationId: id,
      connector: null,
    ));
    expect(parseStationQr(' https://zeus.kz/s/${id.toUpperCase()}/?c=2 '), (
      stationId: id,
      connector: 2,
    ));
  });

  test('anything else is not a ZEUS QR', () {
    for (final raw in [
      '',
      'hello',
      'http://zeus.kz/s/$id',
      'https://zeus.kz/$id',
      'https://zeus.kz/s/123',
      'https://zeus.kz/s/$id/extra',
      'https://zeus.kz/s/$id?c=0',
      'https://zeus.kz/s/$id?c=x',
      'https://zeus.kz/s/$id?c=33',
      'WIFI:S:zeus;T:WPA;P:secret;;',
    ]) {
      expect(parseStationQr(raw), isNull, reason: raw);
    }
  });

  group('qrStartConnector', () {
    final two = [
      connector(),
      connector(id: 'c2', ocpp: 2),
    ];

    test('the free connector from the QR', () {
      expect(qrStartConnector(station(connectors: two), 2)?.id, 'c2');
    });

    test('QR connector busy or unknown → card', () {
      final busy = [
        connector(),
        connector(id: 'c2', ocpp: 2, status: ConnectorStatus.charging),
      ];
      expect(qrStartConnector(station(connectors: busy), 2), isNull);
      expect(qrStartConnector(station(connectors: two), 7), isNull);
    });

    test('no connector in the QR: the only free one, else card', () {
      expect(qrStartConnector(station(), null)?.id, 'c1');
      expect(qrStartConnector(station(connectors: two), null), isNull);
    });

    test('offline station → card', () {
      expect(qrStartConnector(station(online: false), 1), isNull);
    });
  });
}
