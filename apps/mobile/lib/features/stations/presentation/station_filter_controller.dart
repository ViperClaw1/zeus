import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';
import 'package:zeus_mobile/features/stations/domain/station_filter.dart';

final stationFilterProvider = StateProvider<StationFilter>(
  (_) => const StationFilter(),
);

final stationQueryProvider = StateProvider<String>((_) => '');

/// Stations on the map: the loaded list through the chips. Recomputed on
/// every list change (also a `station.status` event replacing a station), so
/// a station whose matching connector frees up or gets taken shows or hides
/// without a reload.
final visibleStationsProvider = Provider<AsyncValue<List<Station>>>((ref) {
  final filter = ref.watch(stationFilterProvider);
  return ref
      .watch(stationsProvider)
      .whenData((list) => list.where(filter.passes).toList());
});

/// Search results: visible stations matching the query; empty query → none.
final searchResultsProvider = Provider<List<Station>>((ref) {
  final query = ref.watch(stationQueryProvider);
  if (query.trim().isEmpty) return const [];
  final visible = ref.watch(visibleStationsProvider).valueOrNull ?? const [];
  return [
    for (final s in visible)
      if (matchesQuery(s, query)) s,
  ];
});
