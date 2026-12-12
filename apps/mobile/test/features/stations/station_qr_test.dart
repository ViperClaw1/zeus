import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_mobile/features/stations/domain/station_qr.dart';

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
}
