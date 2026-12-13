import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/widgets/session_parts.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/charging/presentation/session_controller.dart';

import 'fakes.dart';

void main() {
  (ProviderContainer, FakeSessions) setUp(List<Object> snapshots) {
    final repo = FakeSessions(const [], snapshots);
    final c = ProviderContainer(
      overrides: [sessionsRepositoryProvider.overrideWithValue(repo)],
    )..listen(sessionProvider('sess-1'), (_, _) {});
    return (c, repo);
  }

  testWidgets('refreshes while active, stops polling once final', (
    tester,
  ) async {
    final (c, repo) = setUp([
      session(status: SessionStatus.authorized),
      session(),
      const NetworkFailure(), // a failed poll keeps the last snapshot
      session(status: SessionStatus.completed),
    ]);
    await tester.pump();
    SessionStatus status() => c.read(sessionProvider('sess-1')).value!.status;
    expect(status(), SessionStatus.authorized);
    await tester.pump(SessionController.pollEvery);
    expect(status(), SessionStatus.charging);
    await tester.pump(SessionController.pollEvery);
    expect(status(), SessionStatus.charging);
    await tester.pump(SessionController.pollEvery);
    expect(status(), SessionStatus.completed);
    final gets = repo.gets;
    await tester.pump(SessionController.pollEvery * 3);
    expect(repo.gets, gets);
    c.dispose();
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
    c.dispose();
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
    c.dispose();
  });

  test('gauge: SoC, else the share of the hold spent', () {
    expect(session(soc: 68).progress, 0.68);
    expect(session(cost: 25000).progress, 0.25);
    expect(session(hold: 0).progress, 0);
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
    expect(s.energyWh + s.cost + s.holdAmount, 0);
    expect(s.active, isTrue);
  });
}
