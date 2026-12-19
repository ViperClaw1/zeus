import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/presentation/start_session_controller.dart';

import 'fakes.dart';

void main() {
  Future<int> money() async => 100000;

  (ProviderContainer, FakeSessions) setUp(List<Object> results) {
    final repo = FakeSessions(results);
    final c = ProviderContainer(
      overrides: [sessionsRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    c.listen(startSessionProvider, (_, _) {});
    return (c, repo);
  }

  test('a retry after a network error reuses the idempotency key', () async {
    final (c, repo) = setUp([const NetworkFailure(), 'sess-1']);
    final ctrl = c.read(startSessionProvider.notifier);
    await ctrl.start('c1', money);
    expect(c.read(startSessionProvider).error, isA<NetworkFailure>());
    await ctrl.start('c1', money);
    expect(c.read(startSessionProvider).value, 'sess-1');
    expect(repo.keys, hasLength(2));
    expect(repo.keys.toSet(), hasLength(1));
  });

  test('402 and 409 surface as typed failures', () async {
    final (c, _) = setUp([
      const InsufficientFundsFailure(),
      const ConnectorBusyFailure(),
    ]);
    final ctrl = c.read(startSessionProvider.notifier);
    await ctrl.start('c1', money);
    expect(c.read(startSessionProvider).error, isA<InsufficientFundsFailure>());
    await ctrl.start('c1', money);
    expect(c.read(startSessionProvider).error, isA<ConnectorBusyFailure>());
  });

  test('a tap while starting is ignored', () async {
    final (c, repo) = setUp(['sess-1']);
    final ctrl = c.read(startSessionProvider.notifier);
    await Future.wait([ctrl.start('c1', money), ctrl.start('c1', money)]);
    expect(repo.keys, hasLength(1));
  });

  test('100 ₸ are kept; nothing above them → no request', () async {
    final (c, repo) = setUp(['sess-1']);
    final ctrl = c.read(startSessionProvider.notifier);
    await ctrl.start('c1', () async => 19999);
    expect(c.read(startSessionProvider).error, isA<InsufficientFundsFailure>());
    expect(repo.keys, isEmpty);
    await ctrl.start('c1', () async => 20000);
    expect(repo.amounts, [10000]);
  });

  test('request: the contract limit is an amount', () {
    expect(startRequest('c1', 20000).toJson(), {
      'connectorId': 'c1',
      'limit': {'amount': 20000},
    });
  });
}
