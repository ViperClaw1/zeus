import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charge_limit.dart';
import 'package:zeus_mobile/features/charging/presentation/start_session_controller.dart';

/// Answers from [results] in order: an id or an [AppFailure] to throw.
class FakeSessions implements SessionsRepository {
  FakeSessions(this.results);

  final List<Object> results;
  final keys = <String>[];

  @override
  Future<String> start({
    required String connectorId,
    required ChargeLimit limit,
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    final r = results.removeAt(0);
    if (r is AppFailure) throw r;
    return r as String;
  }
}

void main() {
  const limit = (unit: LimitUnit.money, value: 100000);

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
    await ctrl.start('c1', limit);
    expect(c.read(startSessionProvider).error, isA<NetworkFailure>());
    await ctrl.start('c1', limit);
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
    await ctrl.start('c1', limit);
    expect(c.read(startSessionProvider).error, isA<InsufficientFundsFailure>());
    await ctrl.start('c1', limit);
    expect(c.read(startSessionProvider).error, isA<ConnectorBusyFailure>());
  });

  test('a tap while starting is ignored', () async {
    final (c, repo) = setUp(['sess-1']);
    final ctrl = c.read(startSessionProvider.notifier);
    await Future.wait([ctrl.start('c1', limit), ctrl.start('c1', limit)]);
    expect(repo.keys, hasLength(1));
  });
}
