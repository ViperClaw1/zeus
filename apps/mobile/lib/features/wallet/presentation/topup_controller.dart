import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/profile/history_controller.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/features/wallet/domain/topup.dart';

/// Tiyn: 100–200 000 ₸ (spec wallet-payments, the server checks the same).
const topupMin = 10000;
const topupMax = 20000000;

/// How long the sheet waits for the bank: `pending` is reread every
/// [topupPollIntervalProvider] (tests make it zero), [topupPolls] times.
final topupPollIntervalProvider = Provider<Duration>(
  (_) => const Duration(seconds: 2),
);
const topupPolls = 30;

final topupProvider = AutoDisposeAsyncNotifierProvider<TopupController, Topup?>(
  TopupController.new,
);

/// «Пополнить баланс»: data is the last top-up (null before the first tap).
/// One `Idempotency-Key` per request: a retry of the same amount and card
/// after a network error reuses it, so the bank never charges twice. A final
/// answer (paid or declined) or another amount/card starts a new key.
class TopupController extends AutoDisposeAsyncNotifier<Topup?> {
  String _key = uuidV4();
  (int, String?, bool)? _pendingRequest;

  @override
  FutureOr<Topup?> build() => null;

  /// [cardId] — a saved card; without it a new card, kept if [saveCard].
  Future<void> pay(int amount, {String? cardId, bool saveCard = false}) async {
    if (state.isLoading) return;
    final request = (amount, cardId, saveCard);
    if (request != _pendingRequest) {
      _key = uuidV4();
      _pendingRequest = request;
    }
    state = const AsyncLoading();
    final repository = ref.read(walletRepositoryProvider);
    final interval = ref.read(topupPollIntervalProvider);
    state = await AsyncValue.guard(() async {
      var topup = await repository.createTopup(
        amount: amount,
        idempotencyKey: _key,
        savedCardId: cardId,
        saveCard: saveCard,
      );
      // ponytail: the fake acquirer answers at once; the real one's 3DS page
      // (`redirectUrl`) comes with its contract (ADR-0018).
      for (
        var i = 0;
        topup.status == TopupStatus.pending && i < topupPolls;
        i++
      ) {
        await Future<void>.delayed(interval);
        topup = await repository.topup(topup.id);
      }
      return topup;
    });
    final done = state.valueOrNull?.status;
    if (done == TopupStatus.succeeded || done == TopupStatus.failed) {
      _pendingRequest = null;
    }
    if (done == TopupStatus.succeeded) {
      ref
        ..invalidate(balanceProvider)
        ..invalidate(walletHistoryProvider)
        ..invalidate(savedCardsProvider);
    }
  }
}
