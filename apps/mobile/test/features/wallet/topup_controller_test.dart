import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' show ZeusApi;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/features/wallet/domain/topup.dart';
import 'package:zeus_mobile/features/wallet/presentation/topup_controller.dart';

import '../../helpers.dart';

void main() {
  (ProviderContainer, FakeWallet) setUp() {
    final wallet = FakeWallet()..money = 100;
    final c = ProviderContainer(
      overrides: [
        walletRepositoryProvider.overrideWithValue(wallet),
        topupPollIntervalProvider.overrideWithValue(Duration.zero),
      ],
    );
    addTearDown(c.dispose);
    c.listen(topupProvider, (_, _) {});
    return (c, wallet);
  }

  const paid = Topup(id: 't1', status: TopupStatus.succeeded, amount: 500000);
  const pending = Topup(id: 't1', status: TopupStatus.pending, amount: 500000);
  const declined = Topup(
    id: 't2',
    status: TopupStatus.failed,
    amount: 500000,
    failureCode: 'declined',
  );

  test('paid: the balance is reread', () async {
    final (c, wallet) = setUp();
    expect(await c.read(balanceProvider.future), 100);
    wallet.money = 500100;
    await c.read(topupProvider.notifier).pay(500000);
    expect(c.read(topupProvider).value?.status, TopupStatus.succeeded);
    expect(await c.read(balanceProvider.future), 500100);
  });

  test('pending is polled until the bank answers', () async {
    final (c, wallet) = setUp();
    wallet.topups
      ..clear()
      ..addAll([pending, pending, paid]);
    await c.read(topupProvider.notifier).pay(500000);
    expect(c.read(topupProvider).value, same(paid));
    expect(wallet.requests, hasLength(1));
  });

  test(
    'a retry after a network error reuses the key; a new amount does not',
    () async {
      final (c, wallet) = setUp();
      final ctrl = c.read(topupProvider.notifier);
      wallet.failure = const NetworkFailure();
      await ctrl.pay(500000, cardId: 'card-1');
      expect(c.read(topupProvider).error, isA<NetworkFailure>());
      wallet.failure = null;
      await ctrl.pay(500000, cardId: 'card-1');
      await ctrl.pay(600000, cardId: 'card-1');
      final keys = wallet.requests.map((r) => r.key).toList();
      expect(keys[0], keys[1]);
      expect(keys[2], isNot(keys[1]));
    },
  );

  test('declined: shown; paying again is a new payment', () async {
    final (c, wallet) = setUp();
    wallet.topups
      ..clear()
      ..add(declined);
    final ctrl = c.read(topupProvider.notifier);
    await ctrl.pay(500000);
    expect(c.read(topupProvider).value?.failureCode, 'declined');
    await ctrl.pay(500000);
    expect(wallet.requests[0].key, isNot(wallet.requests[1].key));
  });

  test('a new card is saved, a saved one is not sent again', () async {
    final (c, wallet) = setUp();
    final ctrl = c.read(topupProvider.notifier);
    await ctrl.pay(500000, saveCard: true);
    await ctrl.pay(500000, cardId: 'card-1');
    expect(wallet.requests.map((r) => (r.card, r.save)), [
      (null, true),
      ('card-1', false),
    ]);
  });

  test('a tap while paying is ignored', () async {
    final (c, wallet) = setUp();
    final ctrl = c.read(topupProvider.notifier);
    await Future.wait([ctrl.pay(500000), ctrl.pay(500000)]);
    expect(wallet.requests, hasLength(1));
  });

  test('request: amount and saveCard; a saved card without saveCard', () async {
    final sent = <Object?>[];
    final headers = <String, dynamic>{};
    final dio = Dio(BaseOptions(baseUrl: 'http://x'))
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            sent.add(o.data);
            headers.addAll(o.headers);
            h.reject(DioException(requestOptions: o));
          },
        ),
      );
    final repo = WalletRepository(
      ZeusApi(dio: dio, interceptors: const []).getWalletApi(),
    );
    Future<void> send({String? card, bool save = false}) => expectLater(
      repo.createTopup(
        amount: 500000,
        idempotencyKey: 'k',
        savedCardId: card,
        saveCard: save,
      ),
      throwsA(isA<NetworkFailure>()),
    );
    await send(save: true);
    await send(card: 'card-1', save: true);
    expect(sent.map((s) => jsonDecode(s! as String)), [
      {'amount': 500000, 'saveCard': true},
      {'amount': 500000, 'savedCardId': 'card-1'},
    ]);
    expect(headers['Idempotency-Key'], 'k');
  });
}
