import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:zeus_mobile/app/realtime/realtime_socket.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/domain/station_filter.dart';
import 'package:zeus_mobile/features/stations/presentation/station_filter_controller.dart';

import '../features/stations/fixtures.dart';

/// The server side of one connection: what the app sent, what to send it.
class FakeChannel implements WebSocketChannel {
  final _server = StreamController<dynamic>();
  final sent = <Map<String, dynamic>>[];

  @override
  int? closeCode;

  @override
  Future<void> get ready async {}

  @override
  Stream<dynamic> get stream => _server.stream;

  @override
  late final WebSocketSink sink = _Sink(this);

  void send(Map<String, dynamic> msg) => _server.add(jsonEncode(msg));

  Future<void> close([int? code]) async {
    closeCode = code;
    if (!_server.isClosed) await _server.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Sink implements WebSocketSink {
  _Sink(this._channel);

  final FakeChannel _channel;

  @override
  void add(dynamic data) =>
      _channel.sent.add(jsonDecode(data as String) as Map<String, dynamic>);

  @override
  Future<void> close([int? closeCode, String? closeReason]) =>
      _channel.close(closeCode);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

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

  test('wsUrl: http → ws, https → wss, keeps /v1', () {
    expect(
      wsUrl('http://10.0.2.2:3000/v1', '/ws/stations').toString(),
      'ws://10.0.2.2:3000/v1/ws/stations',
    );
    expect(
      wsUrl('https://zeus.kz/api/v1', '/ws/stations').toString(),
      'wss://zeus.kz/api/v1/ws/stations',
    );
  });

  group('RealtimeSocket', () {
    test('auth first; ready and events go to listeners', () async {
      final ready = <void>[];
      final events = <Map<String, dynamic>>[];
      socket.ready.listen(ready.add);
      socket.events.listen(events.add);
      socket.start();
      await pumpEventQueue();
      expect(channels.single.sent, [
        {'type': 'auth', 'token': 't1'},
      ]);
      channels.single
        ..send({'type': 'ready'})
        ..send({'type': 'station.status', 'station': <String, dynamic>{}});
      await pumpEventQueue();
      expect(ready, hasLength(1));
      expect(events.single['type'], 'station.status');
    });

    test('4401 → fresh token for the rejected one, reconnect', () async {
      socket.start();
      await pumpEventQueue();
      await channels.first.close(RealtimeSocket.unauthorized);
      await pumpEventQueue();
      expect(asked, [null, 't1']);
      expect(channels, hasLength(2));
      expect(channels.last.sent.single['token'], 't2');
    });

    test('drop → reconnect and ready again; stop ends it', () async {
      final ready = <void>[];
      socket.ready.listen(ready.add);
      socket.start();
      await pumpEventQueue();
      channels.first.send({'type': 'ready'});
      await pumpEventQueue();
      await channels.first.close(1006);
      await pumpEventQueue();
      channels.last.send({'type': 'ready'});
      await pumpEventQueue();
      expect(ready, hasLength(2));

      socket.stop();
      await pumpEventQueue();
      expect(channels, hasLength(2));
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
