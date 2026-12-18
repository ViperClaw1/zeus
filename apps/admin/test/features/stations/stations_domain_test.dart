import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';

import '../../helpers.dart';

void main() {
  group('state', () {
    StationState of({
      bool online = true,
      List<ConnectorStatus> c = const [ConnectorStatus.available],
    }) => station(online: online, connectors: c).state;

    test('disabled wins even over offline', () {
      expect(
        station(enabled: false, online: false).state,
        StationState.disabled,
      );
    });

    test('offline wins over the rest', () {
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
        StationState.disabled: 0,
      });
    });

    test('page beyond the end clamps; nothing found → one empty page', () {
      expect(StationsPage.of(all, search: '', tab: null, page: 5).page, 1);
      final none = StationsPage.of(all, search: 'нет', tab: null, page: 3);
      expect(none.rows, isEmpty);
      expect((none.page, none.pageCount), (0, 1));
    });
  });

  group('filter', () {
    final zeus = station(
      id: 'zeus',
      plugs: [
        plug(ConnectorStatus.available),
        plug(ConnectorStatus.charging, type: ConnectorType.gbt, powerKw: 60),
      ],
    );
    final partner = station(
      id: 'partner',
      partnerId: 'p1',
      barrier: true,
      plugs: [
        plug(ConnectorStatus.offline, type: ConnectorType.type2, powerKw: 22),
      ],
    );
    List<String> ids(StationFilter f) => [
      for (final s in [zeus, partner])
        if (f.passes(s)) s.id,
    ];

    test('empty filter passes everything, count 0', () {
      const f = StationFilter();
      expect(ids(f), ['zeus', 'partner']);
      expect(f.count, 0);
    });

    test('owner and barrier', () {
      expect(ids(const StationFilter(owner: StationOwner.zeus)), ['zeus']);
      expect(ids(const StationFilter(owner: StationOwner.partners)), [
        'partner',
      ]);
      expect(ids(const StationFilter(barrier: true)), ['partner']);
    });

    test('types are OR-ed; status does not matter', () {
      expect(ids(const StationFilter(types: {ConnectorType.gbt})), ['zeus']);
      expect(
        ids(
          const StationFilter(types: {ConnectorType.gbt, ConnectorType.type2}),
        ),
        ['zeus', 'partner'],
      );
      expect(ids(const StationFilter(types: {ConnectorType.chademo})), isEmpty);
    });

    test('type and power meet on one connector', () {
      expect(
        ids(const StationFilter(types: {ConnectorType.gbt}, powers: {60})),
        ['zeus'],
      );
      // zeus has GB/T and a 120 kW plug, but no 120 kW GB/T.
      expect(
        ids(const StationFilter(types: {ConnectorType.gbt}, powers: {120})),
        isEmpty,
      );
    });

    test('partner, idle fee, disabled', () {
      final a = station(partnerId: 'p1', idleFee: true);
      final b = station(partnerId: 'p2', enabled: false);
      expect(const StationFilter(partnerId: 'p1').passes(b), isFalse);
      expect(const StationFilter(idleFee: true).passes(a), isTrue);
      expect(const StationFilter(idleFee: true).passes(b), isFalse);
      expect(const StationFilter().passes(b), isTrue); // shown by default
      expect(const StationFilter(showDisabled: false).passes(b), isFalse);
      expect(
        const StationFilter(
          partnerId: 'p1',
          idleFee: true,
          showDisabled: false,
        ).count,
        3,
      );
    });

    test('partners: one entry each with its station count, by name', () {
      final list = StationFilter.partnersOf([
        station(partnerId: 'p2', partnerName: 'Б'),
        station(partnerId: 'p1', partnerName: 'А'),
        station(partnerId: 'p2', partnerName: 'Б'),
        station(),
      ]);
      expect(list, [
        (id: 'p1', name: 'А', stations: 1),
        (id: 'p2', name: 'Б', stations: 2),
      ]);
    });

    test('count: one per chip and switch', () {
      const f = StationFilter(
        owner: StationOwner.partners,
        types: {ConnectorType.ccs2, ConnectorType.gbt},
        powers: {120},
        barrier: true,
      );
      expect(f.count, 5);
    });

    test('power chips: distinct connector powers, ascending', () {
      expect(StationFilter.powersOf([partner, zeus]), [22, 60, 120]);
    });

    test('page applies the filter before tabs and counts', () {
      final page = StationsPage.of(
        [zeus, partner],
        search: '',
        tab: null,
        page: 0,
        filter: const StationFilter(owner: StationOwner.partners),
      );
      expect(page.found, 1);
      expect(page.counts[StationState.offline], 0); // partner is online
      expect(page.rows.single.id, 'partner');
    });
  });
}
