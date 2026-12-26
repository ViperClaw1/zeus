import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
import 'package:zeus_mobile/features/wallet/domain/topup.dart';
import 'package:zeus_mobile/features/wallet/domain/wallet_transaction.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => WalletRepository(ref.watch(zeusApiProvider).getWalletApi()),
);

/// Wraps the generated WalletApi; every error leaves as [AppFailure].
class WalletRepository {
  WalletRepository(this._api);

  final api.WalletApi _api;

  /// In tiyn; a running session is paid from it at the end.
  Future<int> balance() async {
    try {
      return (await _api.getWallet()).data!.balance;
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  /// `GET /wallet/transactions`: newest first, 20 per page; `next` is
  /// `null` on the last page.
  Future<({List<WalletTransaction> items, String? next})> transactions({
    String? cursor,
  }) async {
    try {
      final page = (await _api.listWalletTransactions(cursor: cursor)).data!;
      return (
        items: page.items.map(walletTransactionFromApi).toList(),
        next: page.nextCursor,
      );
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  // Card top-ups and saved cards (spec wallet-payments, ADR-0018).

  /// `POST /wallet/topups`. The same [idempotencyKey] with the same body
  /// returns the same top-up: a retry after a timeout never pays twice.
  Future<Topup> createTopup({
    required int amount,
    required String idempotencyKey,
    String? savedCardId,
    bool saveCard = false,
  }) => _guard(() async {
    final input = api.TopupInput(
      amount: amount,
      savedCardId: savedCardId,
      saveCard: savedCardId == null ? saveCard : null,
    );
    final r = await _api.createTopup(
      idempotencyKey: idempotencyKey,
      topupInput: input,
    );
    return topupFromApi(r.data!);
  });

  /// `GET /wallet/topups/{id}`: the status while the bank answers.
  Future<Topup> topup(String id) => _guard(
    () async => topupFromApi((await _api.getTopup(topupId: id)).data!),
  );

  /// `GET /wallet/cards`, newest first.
  Future<List<SavedCard>> cards() => _guard(
    () async =>
        (await _api.listSavedCards()).data!.map(savedCardFromApi).toList(),
  );
}

Future<T> _guard<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on Object catch (e) {
    throw AppFailure.from(e);
  }
}

Topup topupFromApi(api.Topup t) => Topup(
  id: t.topupId,
  status: TopupStatus.values.byName(t.status.value),
  amount: t.amount,
  failureCode: t.failureCode,
);

SavedCard savedCardFromApi(api.SavedCard c) => SavedCard(
  id: c.id,
  brand: CardBrand.values.byName(c.brand.value),
  last4: c.last4,
  bankName: c.bankName,
);

WalletTransaction walletTransactionFromApi(api.WalletTransaction t) =>
    WalletTransaction(
      id: t.id,
      type: WalletTransactionType.values.byName(t.type.value),
      amount: t.amount,
      createdAt: t.createdAt,
      sessionId: t.sessionId,
      receiptUrl: t.receiptUrl,
      method: switch (t.method?.value) {
        'kaspi' => TopupMethod.kaspi,
        'card' => TopupMethod.card,
        _ => null,
      },
    );

/// `GET /wallet`, read again on `wallet.changed` and on every socket
/// (re)connect. Auto-disposed: the next account must not see this one's money.
/// Screens show `liveBalanceProvider`, which also counts the running session.
final AutoDisposeFutureProvider<int> balanceProvider =
    FutureProvider.autoDispose<int>((ref) {
      refreshFromSocket(ref, event: 'wallet.changed');
      return ref.watch(walletRepositoryProvider).balance();
    });

/// Saved cards for the top-up sheet; reread each time it opens.
final AutoDisposeFutureProvider<List<SavedCard>> savedCardsProvider =
    FutureProvider.autoDispose<List<SavedCard>>(
      (ref) => ref.watch(walletRepositoryProvider).cards(),
    );
