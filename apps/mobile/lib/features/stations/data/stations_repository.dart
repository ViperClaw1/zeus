import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';

final stationsRepositoryProvider = Provider<StationsRepository>(
  (ref) => StationsRepository(ref.watch(zeusApiProvider).getStationsApi()),
);

/// Wraps the generated StationsApi; every error leaves as [AppFailure].
class StationsRepository {
  StationsRepository(this._api);

  final api.StationsApi _api;

  // ponytail: all stations in one call — the network is one city; pass bbox
  // when the list outgrows a single response.
  Future<List<Station>> list() async {
    try {
      final res = await _api.listStations();
      return [
        for (final s in res.data ?? const <api.StationSummary>[]) _station(s),
      ];
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

Station _station(api.StationSummary s) => Station(
  id: s.id,
  number: s.number,
  name: s.name,
  address: s.address,
  lat: s.lat.toDouble(),
  lon: s.lon.toDouble(),
  online: s.online,
  maxPowerKw: s.maxPowerKw.round(),
  availableConnectors: s.availableConnectors,
  totalConnectors: s.totalConnectors,
);

final stationsProvider = FutureProvider<List<Station>>(
  (ref) => ref.watch(stationsRepositoryProvider).list(),
);
