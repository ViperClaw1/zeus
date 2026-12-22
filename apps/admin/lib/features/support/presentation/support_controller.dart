import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/support/data/support_repository.dart';
import 'package:zeus_admin/features/support/domain/support.dart';

/// How often the list and the counters are read again while the section is open.
const supportPoll = Duration(seconds: 30);

/// What the list shows; `status` null — all. Opens on the open ones.
typedef SupportFilter = ({TicketStatus? status, String q});

final AutoDisposeNotifierProvider<SupportFilterController, SupportFilter>
supportFilterProvider =
    NotifierProvider.autoDispose<SupportFilterController, SupportFilter>(
      SupportFilterController.new,
    );

class SupportFilterController extends AutoDisposeNotifier<SupportFilter> {
  Timer? _typing;

  @override
  SupportFilter build() {
    ref.onDispose(() => _typing?.cancel());
    return (status: TicketStatus.open, q: '');
  }

  /// The server searches, so wait until the typing pauses.
  void search(String q) {
    _typing?.cancel();
    _typing = Timer(
      const Duration(milliseconds: 300),
      () => state = (status: state.status, q: q.trim()),
    );
  }

  void showStatus(TicketStatus? status) => state = (status: status, q: state.q);
}

final AutoDisposeFutureProvider<SupportSummary> supportSummaryProvider =
    FutureProvider.autoDispose<SupportSummary>((
      ref,
    ) {
      return ref.watch(supportRepositoryProvider).summary();
    });

final supportTicketsProvider =
    AutoDisposeAsyncNotifierProvider<SupportTicketsController, TicketsPage>(
      SupportTicketsController.new,
    );

/// Pages of 20 with «Показать ещё». ponytail: the screen's poll reloads only the first
/// page (the rest drops); a `support` WS channel if operators miss tickets.
class SupportTicketsController extends AutoDisposeAsyncNotifier<TicketsPage> {
  bool _loadingMore = false;

  @override
  Future<TicketsPage> build() {
    final f = ref.watch(supportFilterProvider);
    return ref.read(supportRepositoryProvider).list(status: f.status, q: f.q);
  }

  /// Throws `AppFailure`; the loaded pages stay.
  Future<void> more() async {
    final page = state.valueOrNull;
    final cursor = page?.nextCursor;
    if (page == null || cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final f = ref.read(supportFilterProvider);
      final next = await ref
          .read(supportRepositoryProvider)
          .list(status: f.status, q: f.q, cursor: cursor);
      state = AsyncData((
        items: [...page.items, ...next.items],
        nextCursor: next.nextCursor,
      ));
    } finally {
      _loadingMore = false;
    }
  }
}
