import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/app/paged_controller.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/features/wallet/domain/wallet_transaction.dart';

final historyProvider =
    AutoDisposeAsyncNotifierProvider<HistoryController, Pages<ChargingSession>>(
      HistoryController.new,
    );

/// «История зарядок»: `GET /sessions` page by page.
class HistoryController extends PagedController<ChargingSession> {
  @override
  Future<({List<ChargingSession> items, String? next})> fetch(
    String? cursor,
  ) => ref.read(sessionsRepositoryProvider).history(cursor: cursor);
}

final walletHistoryProvider =
    AutoDisposeAsyncNotifierProvider<
      WalletHistoryController,
      Pages<WalletTransaction>
    >(WalletHistoryController.new);

/// «Кошелёк»: `GET /wallet/transactions` page by page.
class WalletHistoryController extends PagedController<WalletTransaction> {
  @override
  Future<({List<WalletTransaction> items, String? next})> fetch(
    String? cursor,
  ) => ref.read(walletRepositoryProvider).transactions(cursor: cursor);
}
