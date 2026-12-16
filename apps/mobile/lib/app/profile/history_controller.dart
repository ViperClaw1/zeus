import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';
import 'package:zeus_mobile/features/wallet/data/wallet_repository.dart';
import 'package:zeus_mobile/features/wallet/domain/wallet_transaction.dart';

/// Loaded pages of a list and the cursor of the next one.
class Pages<T> {
  const Pages(this.items, this.next, {this.loadingMore = false});

  final List<T> items;
  final String? next;
  final bool loadingMore;

  bool get hasMore => next != null;
}

/// A cursor-paged list (`GET /sessions`, `GET /wallet/transactions`). A
/// failed next page keeps what is shown; the list asks again when scrolled to
/// the end.
abstract class PagedController<T> extends AutoDisposeAsyncNotifier<Pages<T>> {
  Future<({List<T> items, String? next})> fetch(String? cursor);

  @override
  Future<Pages<T>> build() async {
    final page = await fetch(null);
    return Pages(page.items, page.next);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(Pages(current.items, current.next, loadingMore: true));
    try {
      final page = await fetch(current.next);
      state = AsyncData(Pages([...current.items, ...page.items], page.next));
    } on Object catch (_) {
      state = AsyncData(current);
    }
  }
}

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
