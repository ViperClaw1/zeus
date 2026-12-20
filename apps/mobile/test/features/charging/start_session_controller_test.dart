import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' show ZeusApi;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/presentation/start_session_controller.dart';

import 'fakes.dart';

void main() {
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
    await ctrl.start('c1');
    expect(c.read(startSessionProvider).error, isA<NetworkFailure>());
    await ctrl.start('c1');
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
    await ctrl.start('c1');
    expect(c.read(startSessionProvider).error, isA<InsufficientFundsFailure>());
    await ctrl.start('c1');
    expect(c.read(startSessionProvider).error, isA<ConnectorBusyFailure>());
  });

  test('a tap while starting is ignored', () async {
    final (c, repo) = setUp(['sess-1']);
    final ctrl = c.read(startSessionProvider.notifier);
    await Future.wait([ctrl.start('c1'), ctrl.start('c1')]);
    expect(repo.keys, hasLength(1));
  });

  test('the request is the connector only: no limit', () async {
    final sent = <Object?>[];
    final dio = Dio(BaseOptions(baseUrl: 'http://x'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            sent.add(o.data);
            h.reject(DioException(requestOptions: o));
          },
        ),
      );
    final repo = SessionsRepository(
      ZeusApi(dio: dio, interceptors: const []).getSessionsApi(),
    );
    await expectLater(
      repo.start(connectorId: 'c1', idempotencyKey: 'k'),
      throwsA(isA<NetworkFailure>()),
    );
    expect(jsonDecode(sent.single! as String), {'connectorId': 'c1'});
  });
}
