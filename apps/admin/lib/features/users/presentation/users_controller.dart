import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_admin/features/users/domain/admin_user.dart';
import 'package:zeus_core/zeus_core.dart';

const usersPageSize = 20;

/// What the list shows; `role` null — everyone, `page` is 0-based.
typedef UsersFilter = ({String q, Role? role, int page});

final AutoDisposeNotifierProvider<UsersFilterController, UsersFilter>
usersFilterProvider =
    NotifierProvider.autoDispose<UsersFilterController, UsersFilter>(
      UsersFilterController.new,
    );

class UsersFilterController extends AutoDisposeNotifier<UsersFilter> {
  Timer? _typing;

  @override
  UsersFilter build() {
    ref.onDispose(() => _typing?.cancel());
    return (q: '', role: null, page: 0);
  }

  /// The server searches, so wait until the typing pauses.
  void search(String q) {
    _typing?.cancel();
    _typing = Timer(
      const Duration(milliseconds: 300),
      () => state = (q: q.trim(), role: state.role, page: 0),
    );
  }

  void showRole(Role? role) => state = (q: state.q, role: role, page: 0);

  void showPage(int page) => state = (q: state.q, role: state.role, page: page);
}

/// Keeps the previous page on the screen while the next one loads.
final AutoDisposeFutureProvider<UsersPage> usersProvider =
    FutureProvider.autoDispose<UsersPage>((ref) {
      final f = ref.watch(usersFilterProvider);
      return ref
          .watch(usersRepositoryProvider)
          .list(
            q: f.q,
            role: f.role,
            offset: f.page * usersPageSize,
            limit: usersPageSize,
          );
    });
