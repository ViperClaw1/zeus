import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/domain/station_filter.dart';

import 'fixtures.dart';

void main() {
  group('matchesQuery', () {
    final s = station(name: 'Тёплый берег');

    test('«манаса» finds «пр. Манаса, 101»; number and name too', () {
      expect(matchesQuery(s, 'манаса'), isTrue);
      expect(matchesQuery(s, 'zeus #24'), isTrue);
      expect(matchesQuery(s, '  МАНАСА '), isTrue);
      expect(matchesQuery(s, 'абая'), isFalse);
    });

    test('ё = е', () {
      expect(matchesQuery(s, 'теплый'), isTrue);
      expect(matchesQuery(station(name: 'Теплый'), 'тёплый'), isTrue);
    });
  });

  group('StationFilter', () {
    const ccs2Fast = StationFilter(types: {ConnectorType.ccs2}, fast: true);

    test('no chips → every station, busy and offline too', () {
      const none = StationFilter();
      final busy = station(
        connectors: [connector(status: ConnectorStatus.charging)],
      );
      expect(none.passes(busy), isTrue);
      expect(none.passes(station(online: false)), isTrue);
    });

    test('CCS2 + «Быстрая» needs a free DC CCS2 ≥ 50 kW', () {
      expect(ccs2Fast.passes(station()), isTrue);
      final rejected = {
        'busy': connector(status: ConnectorStatus.occupied),
        'AC': connector(isDc: false),
        '40 kW': connector(powerKw: 40),
        'GB/T': connector(type: ConnectorType.gbt),
      };
      for (final MapEntry(:key, :value) in rejected.entries) {
        expect(
          ccs2Fast.passes(station(connectors: [value])),
          isFalse,
          reason: key,
        );
      }
      expect(ccs2Fast.passes(station(online: false)), isFalse);
    });

    test('types OR: CCS2 or Type 2; conditions on one connector', () {
      const either = StationFilter(
        types: {ConnectorType.ccs2, ConnectorType.type2},
      );
      final type2 = station(
        connectors: [connector(type: ConnectorType.type2, isDc: false)],
      );
      expect(either.passes(type2), isTrue);
      // A free AC Type 2 and a busy DC CCS2: no single fast free connector.
      final split = station(
        connectors: [
          connector(type: ConnectorType.type2, isDc: false),
          connector(id: 'c2', status: ConnectorStatus.charging),
        ],
      );
      expect(const StationFilter(fast: true).passes(split), isFalse);
    });

    test('toggle adds and removes', () {
      final f = const StationFilter().toggle(ConnectorType.gbt).toggleFast();
      expect(f.types, {ConnectorType.gbt});
      expect(f.fast, isTrue);
      expect(f.toggle(ConnectorType.gbt).toggleFast().isEmpty, isTrue);
    });
  });
}
