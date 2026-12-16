import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/app/stations_socket.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';

import '../../helpers.dart';

/// `station.status` payload: a whole `StationSummary`.
Map<String, dynamic> event({
  String id = 's1',
  bool online = true,
  bool enabled = true,
  String status = 'charging',
}) => {
  'type': 'station.status',
  'station': {
    'id': id,
    'number': 'ZEUS #24',
    'name': 'Манаса',
    'lat': 43.23,
    'lon': 76.9,
    'online': online,
    'enabled': enabled,
    'maxPowerKw': 120,
    'availableConnectors': 0,
    'totalConnectors': 1,
    'connectors': [
      {'id': 'c1', 'type': 'CCS2', 'powerKw': 120, 'status': status},
    ],
  },
};

void main() {
  late List<FakeChannel> channels;
  late RealtimeSocket socket;
  late FakeStationsRepository repo;
  late ProviderContainer container;

  setUp(() {
    channels = [];
    socket = RealtimeSocket(
      url: Uri.parse('ws://test/v1/ws/stations'),
      token: ({rejected}) async => 't',
      connect: (_) {
        final c = FakeChannel();
        channels.add(c);
        return c;
      },
      backoff: (_) => Duration.zero,
    )..start();
    repo = FakeStationsRepository([
      station(partnerId: 'p1'),
      station(id: 's2', number: 'ZEUS #25'),
    ]);
    container = ProviderContainer(
      overrides: [
        stationsRepositoryProvider.overrideWithValue(repo),
        stationsSocketProvider.overrideWithValue(socket),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await socket.dispose();
    });
  });

  Future<List<AdminStation>> load() async {
    final list = await container.read(stationsProvider.future);
    await pumpEventQueue();
    return list;
  }

  test('event replaces live fields only; tariff and owner stay', () async {
    await load();
    channels.single.send(event());
    await pumpEventQueue();
    final s = container.read(stationsProvider).requireValue.first;
    expect(s.state, StationState.charging);
    expect(s.live.availableConnectors, 0);
    expect(
      (s.partnerId, s.pricePerKwh, s.address),
      (
        'p1',
        1950,
        'пр. Манаса, 101',
      ),
    );
    expect(container.read(stationsProvider).requireValue[1].live.online, true);
  });

  test('offline event moves the station to «Офлайн»', () async {
    await load();
    channels.single.send(event(online: false, status: 'offline'));
    await pumpEventQueue();
    expect(
      container.read(stationsProvider).requireValue.first.state,
      StationState.offline,
    );
  });

  test('disabled event moves the station to «Выключена»', () async {
    await load();
    channels.single.send(event(enabled: false, status: 'unavailable'));
    await pumpEventQueue();
    expect(
      container.read(stationsProvider).requireValue.first.state,
      StationState.disabled,
    );
  });

  test('setEnabled puts the server answer into the row', () async {
    await load();
    await container
        .read(stationsProvider.notifier)
        .setEnabled('s2', enabled: false);
    expect(repo.toggles, ['s2 false']);
    final list = container.read(stationsProvider).requireValue;
    expect(list[1].state, StationState.disabled);
    expect(list.first.state, StationState.online);
  });

  test('unknown id or malformed event → list unchanged', () async {
    final before = await load();
    channels.single
      ..send(event(id: 'nope'))
      ..send({'type': 'station.status', 'station': 'garbage'});
    await pumpEventQueue();
    expect(container.read(stationsProvider).requireValue, same(before));
  });

  test('every (re)connect reloads GET /admin/stations', () async {
    await load();
    expect(repo.lists, 1);
    channels.single.send({'type': 'ready'});
    await pumpEventQueue();
    expect(repo.lists, 2);
  });
}
