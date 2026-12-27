import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/connection.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';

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
  'enabled': true,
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

  group('reconnectWhenOffline', () {
    late ProviderContainer container;

    setUp(() {
      final wired = Provider<void>((ref) => reconnectWhenOffline(ref, socket));
      container = ProviderContainer()..listen(wired, (_, _) {});
      addTearDown(container.dispose);
      socket.start();
    });

    test(
      'a failed request → a fresh connect while the old one lives',
      () async {
        await pumpEventQueue();
        expect(channels, hasLength(1));
        container.read(onlineProvider.notifier).lost();
        await pumpEventQueue();
        expect(channels, hasLength(2));
      },
    );

    test('in the background the socket stays closed', () async {
      await pumpEventQueue();
      socket.stop();
      container.read(onlineProvider.notifier).lost();
      await pumpEventQueue();
      expect(channels, hasLength(1));
    });
  });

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
      container.listen(stationsProvider, (_, _) {});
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
