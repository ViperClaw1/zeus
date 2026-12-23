import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_charge.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';
import 'package:zeus_core/zeus_core.dart';

/// The station of the page, live from the list; null — not there.
final AutoDisposeProviderFamily<AsyncValue<AdminStation?>, String>
stationProvider = Provider.autoDispose
    .family<AsyncValue<AdminStation?>, String>(
      (ref, id) => ref
          .watch(stationsProvider)
          .whenData((all) => all.where((s) => s.id == id).firstOrNull),
    );

final AutoDisposeStateProvider<StatsQuery> stationStatsQueryProvider =
    StateProvider.autoDispose((ref) => (period: StatsPeriod.day, date: null));

/// While another period loads, the previous numbers stay as the value.
final AutoDisposeFutureProviderFamily<StationStats, String>
stationStatsProvider = FutureProvider.autoDispose.family<StationStats, String>(
  (ref, id) => ref
      .watch(stationsRepositoryProvider)
      .stats(id, ref.watch(stationStatsQueryProvider)),
);

/// For the owner select of the form.
final AutoDisposeFutureProvider<List<StationPartner>> stationPartnersProvider =
    FutureProvider.autoDispose(
      (ref) => ref.watch(stationsRepositoryProvider).partners(),
    );

/// Connector ids with an unlock in flight.
final unlockingProvider = StateProvider<Set<String>>((ref) => const {});

final AutoDisposeAsyncNotifierProviderFamily<
  StationChargesController,
  StationCharges,
  String
>
stationChargesProvider = AsyncNotifierProvider.autoDispose
    .family<StationChargesController, StationCharges, String>(
      StationChargesController.new,
    );

/// «Сессии зарядки» of the station page, 20 a page.
class StationChargesController
    extends AutoDisposeFamilyAsyncNotifier<StationCharges, String> {
  /// Starts over when a charge begins or ends (the live list knows).
  @override
  Future<StationCharges> build(String arg) {
    ref.watch(
      stationProvider(arg).select(
        (s) => s.valueOrNull?.chargingCount,
      ),
    );
    return ref.read(stationsRepositoryProvider).charges(arg);
  }

  /// The next page; a failure is the caller's, what is shown stays.
  Future<void> loadMore() async {
    final shown = state.valueOrNull;
    final next = shown?.next;
    if (shown == null || next == null) return;
    final page = await ref
        .read(stationsRepositoryProvider)
        .charges(arg, cursor: next);
    // Started over meanwhile: this page belongs to the old list.
    if (!identical(state.valueOrNull?.items, shown.items)) return;
    state = AsyncData((
      items: [...shown.items, ...page.items],
      next: page.next,
    ));
  }
}
