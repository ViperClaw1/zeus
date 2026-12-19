import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/testing.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/realtime/session_socket.dart';
import 'package:zeus_mobile/app/widgets/session_parts.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/charging/presentation/session_controller.dart';

import 'fakes.dart';

/// `session.update` payload: `ChargingSession` as the API sends it.
Map<String, dynamic> update({
  String id = 'sess-1',
  String status = 'charging',
  int energyWh = 5000,
}) => {
  'type': 'session.update',
  'session': {
    'id': id,
    'status': status,
    'stationId': 's1',
    'connectorId': 'c1',
    'startedAt': '2026-12-15T10:00:00Z',
    'energyWh': energyWh,
    'powerW': 60000,
    'cost': 9750,
    'holdAmount': 100000,
  },
};

void main() {
  late List<FakeChannel> channels;
  late RealtimeSocket socket;

  (ProviderContainer, FakeSessions) setUp(List<Object> snapshots) {
    channels = [];
    socket = RealtimeSocket(
      url: Uri.parse('ws://test/v1/ws/sessions/sess-1'),
      token: ({rejected}) async => 't',
      connect: (_) {
        final ch = FakeChannel();
        channels.add(ch);
        return ch;
      },
      backoff: (_) => const Duration(hours: 1),
    );
    final repo = FakeSessions(const [], snapshots);
    final c = ProviderContainer(
      overrides: [
        sessionsRepositoryProvider.overrideWithValue(repo),
        sessionSocketProvider.overrideWith((_, _) => socket),
      ],
    )..listen(sessionProvider('sess-1'), (_, _) {});
    addTearDown(() async {
      c.dispose();
      await socket.dispose();
    });
    return (c, repo);
  }

  SessionStatus status(ProviderContainer c) =>
      c.read(sessionProvider('sess-1')).value!.status;

  testWidgets('REST snapshot, then session.update replaces it whole', (
    tester,
  ) async {
    final (c, _) = setUp([session(status: SessionStatus.authorized)]);
    await tester.pump();
    expect(status(c), SessionStatus.authorized);
    expect(channels.single.sent.single['type'], 'auth');

    channels.single.send(update(energyWh: 7400));
    await tester.pump();
    final s = c.read(sessionProvider('sess-1')).value!;
    expect(s.status, SessionStatus.charging);
    expect(s.energyWh, 7400);
    expect(s.cost, 9750);
  });

  testWidgets('foreign id or malformed event → ignored', (tester) async {
    final (c, _) = setUp([session()]);
    await tester.pump();
    channels.single
      ..send(update(id: 'other', status: 'completed'))
      ..send({'type': 'session.update', 'session': 'garbage'});
    await tester.pump();
    expect(status(c), SessionStatus.charging);
  });

  testWidgets('final update closes the socket: no reconnect after', (
    tester,
  ) async {
    final (c, _) = setUp([session()]);
    await tester.pump();
    channels.single.send(update(status: 'completed'));
    await tester.pump();
    expect(status(c), SessionStatus.completed);
    expect(socket.running, isFalse);
  });

  testWidgets('every (re)connect reloads the REST snapshot', (tester) async {
    final (c, repo) = setUp([
      session(),
      const NetworkFailure(), // a failed reload keeps the last snapshot
      session(status: SessionStatus.stopping),
    ]);
    await tester.pump();
    channels.single.send({'type': 'ready'});
    await tester.pump();
    expect(status(c), SessionStatus.charging);
    channels.single.send({'type': 'ready'});
    await tester.pump();
    expect(repo.gets, 3);
    expect(status(c), SessionStatus.stopping);
  });

  testWidgets('already final → no socket at all', (tester) async {
    final (c, _) = setUp([session(status: SessionStatus.completed)]);
    await tester.pump();
    expect(status(c), SessionStatus.completed);
    expect(channels, isEmpty);
  });

  testWidgets('background closes the socket, resume reopens it', (
    tester,
  ) async {
    setUp([session()]);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(socket.running, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(socket.running, isTrue);
    expect(channels, hasLength(2));
  });

  testWidgets('stop: 409 session_finished → refreshed, no error', (
    tester,
  ) async {
    final (c, repo) = setUp([
      session(),
      session(status: SessionStatus.completed),
    ]);
    await tester.pump();
    repo.stopFailure = const UnknownFailure('409 session_finished');
    final ctrl = c.read(sessionProvider('sess-1').notifier);
    expect(await ctrl.stop(), isNull);
    expect(
      c.read(sessionProvider('sess-1')).value!.status,
      SessionStatus.completed,
    );
  });

  testWidgets('stop: a network error while still charging is reported', (
    tester,
  ) async {
    final (c, repo) = setUp([session()]);
    await tester.pump();
    repo.stopFailure = const NetworkFailure();
    expect(
      await c.read(sessionProvider('sess-1').notifier).stop(),
      isA<NetworkFailure>(),
    );
  });

  test('gauge: SoC, else the share of the balance spent', () {
    expect(session(soc: 68).progress(null), 0.68);
    expect(session(cost: 25000).progress(100000), 0.25);
    expect(session().progress(0), 0);
    expect(session().progress(null), 0);
  });

  test('clock', () {
    expect(formatClock(const Duration(minutes: 18, seconds: 42)), '00:18:42');
    expect(formatClock(const Duration(hours: 1, seconds: 5)), '01:00:05');
    expect(formatClock(const Duration(seconds: -3)), '00:00:00');
  });

  test('API → domain: absent numbers are 0', () {
    final s = sessionFromApi(
      api.ChargingSession.fromJson({
        'id': 'sess-1',
        'status': 'stopping',
        'stationId': 's1',
        'connectorId': 'c1',
        'startedAt': '2026-12-13T10:00:00Z',
        'failureReason': null,
      }),
    );
    expect(s.status, SessionStatus.stopping);
    expect(s.energyWh + s.cost, 0);
    expect(s.active, isTrue);
  });
}
