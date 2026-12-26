import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/live_balance.dart';
import 'package:zeus_mobile/app/realtime/session_socket.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';

import '../features/charging/fakes.dart';
import '../helpers.dart';

class _Wallet extends FakeWallet {
  AppFailure? down;

  @override
  Future<int> balance() async {
    if (down case final f?) throw f;
    return money;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // the session's lifecycle listener
  late _Wallet wallet;
  late FakeSessions sessions;
  late FakeChannel app;
  late FakeChannel charging;

  RealtimeSocket socket(void Function(FakeChannel) opened) => RealtimeSocket(
    url: Uri.parse('ws://test'),
    token: ({rejected}) async => 't',
    connect: (_) {
      final c = FakeChannel();
      opened(c);
      return c;
    },
    backoff: (_) => Duration.zero,
  );

  setUp(() {
    wallet = _Wallet()..money = 3344000;
    sessions = FakeSessions();
  });

  /// Every amount a screen would show, in order.
  Future<(ProviderContainer, List<int?>)> start() async {
    final stations = socket((c) => app = c)..start();
    addTearDown(stations.dispose);
    final c = ProviderContainer(
      overrides: [
        walletRepositoryProvider.overrideWithValue(wallet),
        sessionsRepositoryProvider.overrideWithValue(sessions),
        stationsSocketProvider.overrideWithValue(stations),
        sessionSocketProvider.overrideWith((ref, _) {
          final s = socket((c) => charging = c);
          ref.onDispose(s.dispose);
          return s;
        }),
      ],
    );
    addTearDown(c.dispose);
    final shown = <int?>[];
    c.listen(
      liveBalanceProvider,
      (_, next) => shown.add(next),
      fireImmediately: true,
    );
    await pumpEventQueue();
    return (c, shown);
  }

  Map<String, dynamic> update({required int cost, String? status}) => {
    'type': 'session.update',
    'session': {
      'id': 'sess-1',
      'status': status ?? 'charging',
      'stationId': 's1',
      'connectorId': 'c1',
      'startedAt': '2026-12-26T07:00:00.000Z',
      'energyWh': 2222,
      'powerW': 94000,
      'cost': cost,
    },
  };

  void charge(int cost) {
    final s = session(cost: cost);
    sessions
      ..pages[null] = (items: [s], next: null)
      ..snapshots = [s];
  }

  test('cold start: unknown, then the real amount — never zero', () async {
    final (_, shown) = await start();
    expect(shown, [null, 3344000]);
  });

  test('wallet.changed → reread; other events are ignored', () async {
    final (_, shown) = await start();
    wallet.money = 5000000;
    app.send({'type': 'station.status'});
    await pumpEventQueue();
    expect(shown.last, 3344000);
    app.send({'type': 'wallet.changed'});
    await pumpEventQueue();
    expect(shown, [null, 3344000, 5000000]);
  });

  test('offline at start → the amount comes with the connection', () async {
    wallet.down = const NetworkFailure();
    final (_, shown) = await start();
    expect(shown, [null]);
    wallet.down = null;
    app.send({'type': 'ready'});
    await pumpEventQueue();
    expect(shown.last, 3344000);
  });

  test('a failed reread keeps the last amount', () async {
    final (_, shown) = await start();
    wallet.down = const NetworkFailure();
    app.send({'type': 'wallet.changed'});
    await pumpEventQueue();
    expect(shown.last, 3344000);
  });

  test('charging: the cost is taken off live, never below zero', () async {
    charge(26600);
    final (c, _) = await start();
    expect(c.read(liveBalanceProvider), 3317400);
    charging.send(update(cost: 100000));
    await pumpEventQueue();
    expect(c.read(liveBalanceProvider), 3244000);
    charging.send(update(cost: 9999999));
    await pumpEventQueue();
    expect(c.read(liveBalanceProvider), 0);
  });

  test('the end: the settled amount, without a jump up', () async {
    charge(100000);
    final (c, shown) = await start();
    expect(shown.last, 3244000);
    shown.clear();
    wallet.money = 3244000;
    sessions.pages.clear();
    charging.send(update(cost: 100000, status: 'completed'));
    await pumpEventQueue();
    expect(c.read(liveBalanceProvider), 3244000);
    expect(shown.toSet().difference({3244000}), isEmpty);
  });

  test('signed out and in: the amount of the last account is gone', () async {
    final c = ProviderContainer(
      overrides: [
        walletRepositoryProvider.overrideWithValue(wallet),
        sessionsRepositoryProvider.overrideWithValue(sessions),
        stationsSocketProvider.overrideWithValue(null),
      ],
    );
    addTearDown(c.dispose);
    final home = c.listen(liveBalanceProvider, (_, _) {});
    await pumpEventQueue();
    expect(home.read(), 3344000);
    home.close();
    await pumpEventQueue();
    expect(c.read(liveBalanceProvider), isNull);
  });
}
