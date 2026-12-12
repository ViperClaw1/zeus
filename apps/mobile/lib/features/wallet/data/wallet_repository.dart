import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => WalletRepository(ref.watch(zeusApiProvider).getWalletApi()),
);

/// Wraps the generated WalletApi; every error leaves as [AppFailure].
class WalletRepository {
  WalletRepository(this._api);

  final api.WalletApi _api;

  /// Spendable balance in tiyn (`user_wallet`; holds are not in it).
  Future<int> balance() async {
    try {
      final res = await _api.getWallet();
      return res.data!.balance;
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

final balanceProvider = FutureProvider<int>(
  (ref) => ref.watch(walletRepositoryProvider).balance(),
);
