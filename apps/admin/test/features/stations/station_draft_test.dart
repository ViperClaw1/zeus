import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_admin/features/stations/domain/station_stats.dart';
import 'package:zeus_admin/features/stations/presentation/station_form.dart';

import '../../helpers.dart';

void main() {
  test('coordinates: as maps copy them', () {
    expect(parseCoordinates('43.2380, 76.9450'), (lat: 43.238, lon: 76.945));
    expect(parseCoordinates(' -43.2 -176 '), (lat: -43.2, lon: -176.0));
    for (final bad in ['', '43.2', '91, 10', '10, 181', '43,23, 76,94', 'a']) {
      expect(parseCoordinates(bad), isNull, reason: bad);
    }
  });

  test('rate: percent to basis points', () {
    expect(parseRate('50'), 5000);
    expect(parseRate('12,25'), 1225);
    expect(parseRate('0'), 0);
    expect(parseRate('100'), 10000);
    for (final bad in ['', '100,01', '1,234', '-5']) {
      expect(parseRate(bad), isNull, reason: bad);
    }
  });

  test('power: above 0, up to 1000', () {
    expect(parsePower('7,4'), 7.4);
    expect(parsePower('1000'), 1000);
    for (final bad in ['', '0', '1000,1', 'NaN', '1 2']) {
      expect(parsePower(bad), isNull, reason: bad);
    }
  });

  test('barrier phones: +7 only, up to 5', () {
    expect(parseBarrierPhones('8 700 123 45 67, +77001234568'), [
      '+77001234567',
      '+77001234568',
    ]);
    expect(parseBarrierPhones(' '), isEmpty);
    expect(parseBarrierPhones('+996700123456'), isNull);
    expect(parseBarrierPhones('123'), isNull);
    expect(
      parseBarrierPhones(
        [for (var i = 0; i < 6; i++) '+7700123456$i'].join(','),
      ),
      isNull,
    );
  });

  test('a new connector takes the lowest free number', () {
    expect(freeConnectorNumber([]), 1);
    expect(freeConnectorNumber([1, 3]), 2);
  });

  test('an untouched form sends the same station', () {
    final from = stationDraft(
      partnerId: 'p1',
      rateBp: 1225,
      barrierPhones: const ['+77001234567'],
    );
    final form = StationForm(from);
    addTearDown(form.dispose);
    expect(form.ready, isTrue);
    final d = form.draft;
    expect(
      (d.enabled, d.stationNo, d.name, d.address, d.lat, d.lon, d.ocppId),
      (true, 24, 'Манаса', 'пр. Манаса, 101', 43.238, 76.945, 'SIM-1'),
    );
    expect(
      (d.partnerId, d.partnerRateBp, d.pricePerKwh, d.idleFeePerMinute),
      ('p1', 1225, 1950, null),
    );
    expect(d.barrierPhones, ['+77001234567']);
    expect(
      [for (final c in d.connectors) (c.number, c.type, c.dc, c.powerKw)],
      [
        (1, ConnectorType.ccs2, true, 120),
        (2, ConnectorType.type2, false, 7.4),
      ],
    );
  });

  test('ZEUS station has no rate; a barrier may have no number yet', () {
    final form = StationForm(stationDraft(partnerId: 'p1', rateBp: 5000));
    addTearDown(form.dispose);
    form
      ..partnerId = null
      ..barrier = true;
    expect(form.ready, isTrue);
    expect(form.draft.partnerRateBp, isNull);
    expect(form.draft.barrierPhones, isEmpty);
  });

  test('stats: peak by energy, mean with the interrupted charges', () {
    final s = stationStats();
    expect((s.peak!.from.hour, s.averageMinutes), (14, 30));
    const none = StatsTotals(revenue: 0, energyWh: 0, sessions: 0);
    final empty = StationStats(
      period: StatsPeriod.day,
      from: s.from,
      to: s.to,
      totals: none,
      previous: none,
      series: const [],
    );
    expect((empty.peak, empty.averageMinutes), (null, null));
  });
}
