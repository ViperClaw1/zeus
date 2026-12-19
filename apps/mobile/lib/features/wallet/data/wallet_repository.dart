import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/features/wallet/domain/wallet_transaction.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => WalletRepository(ref.watch(zeusApiProvider).getWalletApi()),
);

/// Wraps the generated WalletApi; every error leaves as [AppFailure].
class WalletRepository {
  WalletRepository(this._api);

  final api.WalletApi _api;

  /// What can be spent now, in tiyn: holds are not in it.
  Future<int> spendable() async => (await _wallet()).balance;

  /// The client's money in tiyn, with the part held for a running session:
  /// the customer has no notion of a hold, so it must not look spent.
  Future<int> balance() async {
    final w = await _wallet();
    return w.balance + w.held;
  }

  Future<api.Wallet> _wallet() async {
    try {
      return (await _api.getWallet()).data!;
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
}

WalletTransaction walletTransactionFromApi(api.WalletTransaction t) =>
    WalletTransaction(
      id: t.id,
      type: WalletTransactionType.values.byName(t.type.value),
      amount: t.amount,
      createdAt: t.createdAt,
      sessionId: t.sessionId,
      method: switch (t.method?.value) {
        'kaspi' => TopupMethod.kaspi,
        'card' => TopupMethod.card,
        _ => null,
      },
    );

final balanceProvider = FutureProvider<int>(
  (ref) => ref.watch(walletRepositoryProvider).balance(),
);
