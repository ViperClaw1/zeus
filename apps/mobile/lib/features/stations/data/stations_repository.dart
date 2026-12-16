import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/app/providers.dart';
import 'package:zeus_mobile/app/realtime/stations_socket.dart';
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
        for (final s in res.data ?? const <api.StationSummary>[])
          stationFromApi(s),
      ];
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  Future<StationDetails> details(String id) async {
    try {
      final s = (await _api.getStation(stationId: id)).data!;
      return StationDetails(
        // `Station` is `StationSummary` plus photos and tariff.
        station: stationFromJson(s.toJson()),
        photos: s.photos ?? const [],
        pricePerKwh: s.tariff.pricePerKwh,
        barrierPhones: s.barrierPhones,
      );
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

/// DTO → domain; also for `station.status` events (same schema).
Station stationFromApi(api.StationSummary s) => Station(
  id: s.id,
  number: s.number,
  name: s.name,
  address: s.address,
  lat: s.lat.toDouble(),
  lon: s.lon.toDouble(),
  // One «Недоступна» for no link and disabled in the admin (design.md,
  // questions 10–11): the client never tells them apart.
  online: s.online && s.enabled,
  maxPowerKw: s.maxPowerKw.round(),
  availableConnectors: s.availableConnectors,
  totalConnectors: s.totalConnectors,
  connectors: [for (final c in s.connectors) connectorFromApi(c)],
);

StationConnector connectorFromApi(api.Connector c) => StationConnector(
  id: c.id,
  ocppConnectorId: c.ocppConnectorId,
  type: switch (c.type) {
    api.ConnectorType.CCS2 => ConnectorType.ccs2,
    api.ConnectorType.TYPE2 => ConnectorType.type2,
    api.ConnectorType.GBT => ConnectorType.gbt,
    api.ConnectorType.CHADEMO => ConnectorType.chademo,
  },
  powerKw: c.powerKw.round(),
  isDc: c.currentType == api.ConnectorCurrentTypeEnum.DC,
  status: switch (c.status) {
    api.ConnectorStatus.available => ConnectorStatus.available,
    api.ConnectorStatus.occupied => ConnectorStatus.occupied,
    api.ConnectorStatus.charging => ConnectorStatus.charging,
    api.ConnectorStatus.faulted => ConnectorStatus.faulted,
    api.ConnectorStatus.unavailable => ConnectorStatus.unavailable,
    api.ConnectorStatus.offline => ConnectorStatus.offline,
  },
);

/// `station.status` payload (a whole `StationSummary`) → domain.
Station stationFromJson(Object? json) =>
    stationFromApi(api.StationSummary.fromJson(json! as Map<String, dynamic>));

final stationsProvider =
    AsyncNotifierProvider<StationsController, List<Station>>(
      StationsController.new,
    );

/// `GET /stations`, then live statuses from WS `/v1/ws/stations`: an event
/// replaces its station whole by `id` (no field merging); an unknown `id` is
/// ignored — the admin adds stations, the next reload brings them. Every
/// socket (re)connect reloads the list: events missed offline are not
/// replayed (ADR-0012).
class StationsController extends AsyncNotifier<List<Station>> {
  @override
  Future<List<Station>> build() {
    final socket = ref.watch(stationsSocketProvider);
    if (socket != null) {
      final subs = [
        socket.events.listen(_onEvent),
        socket.ready.listen((_) => unawaited(_reload())),
      ];
      ref.onDispose(() {
        for (final sub in subs) {
          unawaited(sub.cancel());
        }
      });
    }
    return ref.watch(stationsRepositoryProvider).list();
  }

  void _onEvent(Map<String, dynamic> msg) {
    final list = state.valueOrNull;
    if (msg['type'] != 'station.status' || list == null) return;
    final Station station;
    try {
      station = stationFromJson(msg['station']);
    } on Object {
      return; // a malformed event must not break the map
    }
    final i = list.indexWhere((s) => s.id == station.id);
    if (i < 0) return;
    state = AsyncData([...list]..[i] = station);
  }

  Future<void> _reload() async {
    try {
      state = AsyncData(await ref.read(stationsRepositoryProvider).list());
    } on AppFailure {
      // Keep the last list; the next reconnect tries again.
    }
  }
}

/// `GET /stations/{id}`, once per open card; retry invalidates this one.
final AutoDisposeFutureProviderFamily<StationDetails, String>
stationRequestProvider = FutureProvider.autoDispose
    .family<StationDetails, String>(
      (ref, id) => ref.watch(stationsRepositoryProvider).details(id),
    );

/// The card with live connector statuses: the map list (WS) replaces the
/// fetched station without another request.
final AutoDisposeProviderFamily<AsyncValue<StationDetails>, String>
stationDetailsProvider = Provider.autoDispose
    .family<AsyncValue<StationDetails>, String>((ref, id) {
      final live = ref.watch(
        stationsProvider.select(
          (list) => list.valueOrNull?.where((s) => s.id == id).firstOrNull,
        ),
      );
      return ref
          .watch(stationRequestProvider(id))
          .whenData((d) => live == null ? d : d.withLive(live));
    });
