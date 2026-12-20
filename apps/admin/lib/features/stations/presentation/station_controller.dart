import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/features/finance/domain/network_stats.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_admin/features/stations/domain/station_stats.dart';
import 'package:zeus_admin/features/stations/presentation/stations_controller.dart';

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
