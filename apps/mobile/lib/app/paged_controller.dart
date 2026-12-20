import 'package:flutter_riverpod/flutter_riverpod.dart';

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
/// the end. A mixin, so that family notifiers can use it too.
mixin Paged<T> {
  AsyncValue<Pages<T>> get state;
  set state(AsyncValue<Pages<T>> value);

  Future<({List<T> items, String? next})> fetch(String? cursor);

  Future<Pages<T>> firstPage() async {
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

/// [Paged] without an argument.
abstract class PagedController<T> extends AutoDisposeAsyncNotifier<Pages<T>>
    with Paged<T> {
  @override
  Future<Pages<T>> build() => firstPage();
}
