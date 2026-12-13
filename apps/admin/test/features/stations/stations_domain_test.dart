import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';

import '../../helpers.dart';

void main() {
  group('state', () {
    StationState of({
      bool online = true,
      List<ConnectorStatus> c = const [ConnectorStatus.available],
    }) => station(online: online, connectors: c).state;

    test('offline wins over everything', () {
      expect(
        of(online: false, c: [ConnectorStatus.faulted]),
        StationState.offline,
      );
    });

    test('faulted → error, even while another connector charges', () {
      expect(
        of(c: [ConnectorStatus.charging, ConnectorStatus.faulted]),
        StationState.error,
      );
    });

    test('charging → charging; otherwise online', () {
      expect(
        of(c: [ConnectorStatus.available, ConnectorStatus.charging]),
        StationState.charging,
      );
      expect(
        of(c: [ConnectorStatus.occupied, ConnectorStatus.unavailable]),
        StationState.online,
      );
    });
  });

  test('search: number, name, address; case and «ё» ignored', () {
    final s = station(address: 'ул. Пушкина, 1');
    expect(s.matches('zeus #24'), isTrue);
    expect(s.matches('МАНАСА'), isTrue);
    expect(s.matches('пушкина'), isTrue);
    expect(station(address: 'ул. Ёлочная').matches('елоч'), isTrue);
    expect(s.matches('абай'), isFalse);
    expect(s.matches('  '), isTrue);
  });

  group('StationsPage', () {
    final all = [
      for (var i = 0; i < 10; i++) station(id: 'on$i', number: 'ZEUS #$i'),
      station(id: 'off', number: 'ZEUS #90', online: false),
      station(
        id: 'err',
        number: 'ZEUS #91',
        connectors: [ConnectorStatus.faulted],
      ),
    ];

    test('8 a page; the last page holds the rest', () {
      final first = StationsPage.of(all, search: '', tab: null, page: 0);
      expect(first.rows, hasLength(8));
      expect(first.pageCount, 2);
      expect(first.total, 12);
      final second = StationsPage.of(all, search: '', tab: null, page: 1);
      expect(second.rows.map((s) => s.id), ['on8', 'on9', 'off', 'err']);
    });

    test('tab picks rows; counts follow the search', () {
      final page = StationsPage.of(
        all,
        search: '#9',
        tab: StationState.offline,
        page: 0,
      );
      expect(page.rows.single.id, 'off');
      expect(page.found, 3); // #9, #90, #91
      expect(page.counts, {
        StationState.online: 1,
        StationState.charging: 0,
        StationState.offline: 1,
        StationState.error: 1,
      });
    });

    test('page beyond the end clamps; nothing found → one empty page', () {
      expect(StationsPage.of(all, search: '', tab: null, page: 5).page, 1);
      final none = StationsPage.of(all, search: 'нет', tab: null, page: 3);
      expect(none.rows, isEmpty);
      expect((none.page, none.pageCount), (0, 1));
    });
  });
}
