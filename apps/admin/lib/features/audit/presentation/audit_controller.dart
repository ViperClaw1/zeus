import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/audit/data/audit_repository.dart';
import 'package:zeus_admin/features/audit/domain/audit.dart';

/// Lives while the settings screen watches it: «История цены» sets it
/// before the journal tab opens.
final AutoDisposeStateProvider<AuditFilter> auditFilterProvider =
    StateProvider.autoDispose((ref) => const AuditFilter());

final auditProvider =
    AutoDisposeAsyncNotifierProvider<AuditController, AuditPage>(
      AuditController.new,
    );

/// Pages of 50, «Показать ещё» appends the next one.
class AuditController extends AutoDisposeAsyncNotifier<AuditPage> {
  bool _loadingMore = false;

  @override
  Future<AuditPage> build() =>
      ref.read(auditRepositoryProvider).page(ref.watch(auditFilterProvider));

  /// Throws `AppFailure`; the loaded pages stay.
  Future<void> more() async {
    final page = state.valueOrNull;
    final cursor = page?.next;
    if (page == null || cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await ref
          .read(auditRepositoryProvider)
          .page(ref.read(auditFilterProvider), cursor: cursor);
      state = AsyncData((
        items: [...page.items, ...next.items],
        next: next.next,
      ));
    } finally {
      _loadingMore = false;
    }
  }
}
