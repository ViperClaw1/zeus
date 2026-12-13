import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/domain/station_filter.dart';
import 'package:zeus_mobile/features/stations/presentation/station_filter_controller.dart';

import '../features/stations/fixtures.dart';

class ScriptedStations implements StationsRepository {
  ScriptedStations(this.next);

  List<Station> next;
  int calls = 0;

  @override
  Future<StationDetails> details(String id) => throw UnimplementedError();

  @override
  Future<List<Station>> list() async {
    calls++;
    return next;
  }
}

Map<String, dynamic> summaryJson({
  String id = 's1',
  bool online = true,
  String status = 'available',
}) => {
  'id': id,
  'number': 'ZEUS #24',
  'name': 'Манаса',
  'address': 'пр. Манаса, 101',
  'lat': 43.23,
  'lon': 76.9,
  'online': online,
  'maxPowerKw': 120,
  'availableConnectors': status == 'available' ? 1 : 0,
  'totalConnectors': 1,
  'connectors': [
    {
      'id': 'c9',
      'ocppConnectorId': 1,
      'type': 'CCS2',
      'powerKw': 120,
      'currentType': 'DC',
      'status': status,
    },
  ],
};

void main() {
  late List<FakeChannel> channels;
  late List<String?> asked;
  late RealtimeSocket socket;

  setUp(() {
    channels = [];
    asked = [];
    var issued = 0;
    socket = RealtimeSocket(
      url: Uri.parse('ws://test/v1/ws/stations'),
      token: ({rejected}) async {
        asked.add(rejected);
        return 't${++issued}';
      },
      connect: (_) {
        final c = FakeChannel();
        channels.add(c);
        return c;
      },
      backoff: (_) => Duration.zero,
    );
  });

  tearDown(() => socket.dispose());

  group('StationsController', () {
    late ScriptedStations repo;
    late ProviderContainer container;

    setUp(() {
      repo = ScriptedStations([
        station(),
        station(id: 's2', number: 'ZEUS #7'),
      ]);
      container = ProviderContainer(
        overrides: [
          stationsRepositoryProvider.overrideWithValue(repo),
          stationsSocketProvider.overrideWithValue(socket),
        ],
      );
      addTearDown(container.dispose);
      socket.start();
    });

    Future<List<Station>> load() async {
      container.listen(visibleStationsProvider, (_, _) {});
      final list = await container.read(stationsProvider.future);
      await pumpEventQueue();
      return list;
    }

    test('station.status replaces the station whole by id', () async {
      await load();
      channels.single.send({
        'type': 'station.status',
        'station': summaryJson(online: false, status: 'offline'),
      });
      await pumpEventQueue();
      final s1 = container.read(stationsProvider).requireValue.first;
      expect(s1.online, isFalse);
      expect(s1.connectors.single.id, 'c9');
      expect(s1.connectors.single.status, ConnectorStatus.offline);
      expect(container.read(stationsProvider).requireValue, hasLength(2));
    });

    test('unknown id or malformed event → list unchanged', () async {
      final before = await load();
      channels.single
        ..send({'type': 'station.status', 'station': summaryJson(id: 'new')})
        ..send({'type': 'station.status', 'station': 'garbage'});
      await pumpEventQueue();
      expect(container.read(stationsProvider).requireValue, same(before));
    });

    test(
      'filter follows events: CCS2 drops a busy station, then back',
      () async {
        await load();
        container.read(stationFilterProvider.notifier).state =
            const StationFilter(types: {ConnectorType.ccs2});
        List<String> visible() => [
          for (final s in container.read(visibleStationsProvider).requireValue)
            s.id,
        ];
        expect(visible(), ['s1', 's2']);

        channels.single.send({
          'type': 'station.status',
          'station': summaryJson(status: 'charging'),
        });
        await pumpEventQueue();
        expect(visible(), ['s2']);

        channels.single.send({
          'type': 'station.status',
          'station': summaryJson(),
        });
        await pumpEventQueue();
        expect(visible(), ['s1', 's2']);
      },
    );

    test('every (re)connect reloads GET /stations', () async {
      await load();
      expect(repo.calls, 1);
      repo.next = [station(id: 's3')];
      channels.single.send({'type': 'ready'});
      await pumpEventQueue();
      expect(repo.calls, 2);
      expect(
        container.read(stationsProvider).requireValue.single.id,
        's3',
      );
    });
  });
}
