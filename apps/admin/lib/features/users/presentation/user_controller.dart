import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/users/data/partners_repository.dart';
import 'package:zeus_admin/features/users/data/users_repository.dart';
import 'package:zeus_admin/features/users/domain/partner_profile.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';

final AutoDisposeFutureProviderFamily<UserCard, String> userCardProvider =
    FutureProvider.autoDispose.family<UserCard, String>(
      (ref, id) => ref.watch(usersRepositoryProvider).card(id),
    );

final AutoDisposeAsyncNotifierProviderFamily<
  UserChargesController,
  UserCharges,
  String
>
userChargesProvider = AsyncNotifierProvider.autoDispose
    .family<UserChargesController, UserCharges, String>(
      UserChargesController.new,
    );

class UserChargesController
    extends AutoDisposeFamilyAsyncNotifier<UserCharges, String> {
  /// Starts over when a charge begins or ends.
  @override
  Future<UserCharges> build(String arg) {
    ref.watch(
      userCardProvider(arg).select((card) => card.valueOrNull?.active?.id),
    );
    return ref.watch(usersRepositoryProvider).charges(arg);
  }

  /// The next page; a failure is the caller's, what is shown stays.
  Future<void> loadMore() async {
    final shown = state.valueOrNull;
    final next = shown?.next;
    if (shown == null || next == null) return;
    final page = await ref
        .read(usersRepositoryProvider)
        .charges(arg, cursor: next);
    // Started over meanwhile: this page belongs to the old list.
    if (!identical(state.valueOrNull?.items, shown.items)) return;
    state = AsyncData((
      items: [...shown.items, ...page.items],
      next: page.next,
    ));
  }
}

final AutoDisposeFutureProviderFamily<PartnerProfile, String>
partnerProfileProvider = FutureProvider.autoDispose
    .family<PartnerProfile, String>(
      (ref, id) => ref.watch(partnersRepositoryProvider).profile(id),
    );

final AutoDisposeFutureProviderFamily<List<PartnerDocument>, String>
partnerDocumentsProvider = FutureProvider.autoDispose
    .family<List<PartnerDocument>, String>(
      (ref, id) => ref.watch(partnersRepositoryProvider).documents(id),
    );
