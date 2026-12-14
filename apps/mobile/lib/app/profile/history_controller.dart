import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/charging/data/sessions_repository.dart';
import 'package:zeus_mobile/features/charging/domain/charging_session.dart';

/// Loaded pages of «История зарядок» and the cursor of the next one.
class HistoryState {
  const HistoryState(this.items, this.next, {this.loadingMore = false});

  final List<ChargingSession> items;
  final String? next;
  final bool loadingMore;

  bool get hasMore => next != null;
}

final historyProvider =
    AutoDisposeAsyncNotifierProvider<HistoryController, HistoryState>(
      HistoryController.new,
    );

/// `GET /sessions` page by page. A failed next page keeps what is shown;
/// the list asks again when scrolled to the end.
class HistoryController extends AutoDisposeAsyncNotifier<HistoryState> {
  SessionsRepository get _repo => ref.read(sessionsRepositoryProvider);

  @override
  Future<HistoryState> build() async {
    final page = await _repo.history();
    return HistoryState(page.items, page.next);
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || !current.hasMore || current.loadingMore) return;
    state = AsyncData(
      HistoryState(current.items, current.next, loadingMore: true),
    );
    try {
      final page = await _repo.history(cursor: current.next);
      state = AsyncData(
        HistoryState([...current.items, ...page.items], page.next),
      );
    } on Object catch (_) {
      state = AsyncData(current);
    }
  }
}
