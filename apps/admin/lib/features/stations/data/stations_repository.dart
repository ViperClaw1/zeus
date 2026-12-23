import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/picked_file.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/app/stats_from_api.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_charge.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_admin/features/users/domain/user_card.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final stationsRepositoryProvider = Provider<StationsRepository>(
  (ref) => StationsRepository(ref.watch(zeusApiProvider).getAdminApi()),
);

/// Station's answer to a remote command (`CommandOutcome`).
enum CommandResult { accepted, rejected, failed }

typedef StationOutcome = ({CommandResult result, String? reason});

/// Wraps the generated AdminApi; every error leaves as [AppFailure].
class StationsRepository {
  StationsRepository(this._api);

  final api.AdminApi _api;

  // ponytail: the whole network in one call — one city, a few dozen
  // stations; server paging when it reaches hundreds.
  Future<List<AdminStation>> list() => _guard(
    () async => [
      for (final s
          in (await _api.listAdminStations()).data ??
              const <api.AdminStation>[])
        adminStationFromApi(s),
    ],
  );

  /// One fresh station: the reset confirm needs today's `activeSessions`.
  Future<AdminStation> get(String id) =>
      _guard(() async => adminStationFromApi(await _fetch(id)));

  /// Soft Reset; the server waits up to 40 s for the station.
  Future<StationOutcome> reset(String id) =>
      _guard(() async => _outcome(await _api.resetStation(stationId: id)));

  /// Frees the cable; stops the charge when one is running on it.
  Future<StationOutcome> unlock(String id, String connectorId) => _guard(
    () async => _outcome(
      await _api.unlockConnector(stationId: id, connectorId: connectorId),
    ),
  );

  /// «Вкл»: the contract has no PATCH, so the fresh station is read and
  /// `PUT` back whole with another `enabled` (admin-panel.md).
  Future<AdminStation> setEnabled(String id, {required bool enabled}) async =>
      save(id, (await draft(id)).withEnabled(enabled: enabled));

  /// The fresh station as the form edits it.
  Future<StationDraft> draft(String id) =>
      _guard(() async => stationDraftFromApi(await _fetch(id)));

  /// [id] null — a new station.
  Future<AdminStation> save(String? id, StationDraft draft) => _guard(() async {
    final input = stationInputOf(draft);
    final res = id == null
        ? await _api.createStation(stationInput: input)
        : await _api.updateStation(stationId: id, stationInput: input);
    return adminStationFromApi(res.data!);
  });

  /// 20 charges after [cursor], new first, with who charged.
  Future<StationCharges> charges(String id, {String? cursor}) =>
      _guard(() async {
        final p = (await _api.listAdminStationSessions(
          stationId: id,
          cursor: cursor,
        )).data!;
        return (
          items: [for (final s in p.items) _stationCharge(s)],
          next: p.nextCursor,
        );
      });

  /// One price for [ids], all or nothing (`POST /admin/tariffs`); the idle
  /// fee stays. Answers the stations with it.
  Future<List<AdminStation>> setPrice(Set<String> ids, int pricePerKwh) =>
      _guard(
        () async => [
          for (final s in (await _api.changeTariffs(
            tariffChange: api.TariffChange(
              stationIds: ids,
              pricePerKwh: pricePerKwh,
            ),
          )).data!)
            adminStationFromApi(s),
        ],
      );

  Future<StationStats> stats(String id, StatsQuery query) => _guard(() async {
    final s = (await _api.getAdminStationStats(
      stationId: id,
      period: query.period.name,
      date: query.date,
    )).data!;
    return StationStats(
      period: query.period,
      from: almatyTime(s.from),
      to: almatyTime(s.to),
      totals: statsTotalsFromApi(s.totals),
      previous: statsTotalsFromApi(s.previous),
      series: statsSeriesFromApi(s.series),
      connectors: {
        for (final c in s.connectors)
          c.connectorId: (sessions: c.sessions, energyWh: c.energyWh),
      },
    );
  });

  Future<AdminStation> addPhoto(String id, PickedFile file) => _guard(
    () async => adminStationFromApi(
      (await _api.addStationPhoto(
        stationId: id,
        // The server goes by the type of the part, not by the name.
        file: MultipartFile.fromBytes(
          file.bytes,
          filename: file.name,
          contentType: photoType(file.name),
        ),
      )).data!,
    ),
  );

  /// A photo's id is the last segment of its [url].
  Future<void> deletePhoto(String id, String url) => _guard(
    () => _api.deleteStationPhoto(
      stationId: id,
      photoId: Uri.parse(url).pathSegments.last,
    ),
  );

  /// Everyone a station can belong to, by name.
  Future<List<StationPartner>> partners() => _guard(() async {
    const limit = 100;
    final found = <StationPartner>[];
    while (true) {
      final page = (await _api.listAdminUsers(
        role: api.Role.partner,
        offset: found.length,
        limit: limit,
      )).data!;
      found.addAll([
        for (final u in page.items)
          (id: u.id, name: u.name ?? formatPhone(u.phone)),
      ]);
      if (page.items.length < limit) {
        return found..sort((a, b) => a.name.compareTo(b.name));
      }
    }
  });

  Future<api.AdminStation> _fetch(String id) async =>
      (await _api.getAdminStation(stationId: id)).data!;

  static StationOutcome _outcome(Response<api.CommandOutcome> res) => (
    result: switch (res.data!.status) {
      api.CommandOutcomeStatusEnum.accepted => CommandResult.accepted,
      api.CommandOutcomeStatusEnum.rejected => CommandResult.rejected,
      api.CommandOutcomeStatusEnum.failed => CommandResult.failed,
    },
    reason: res.data!.reason,
  );

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }
}

/// By the extension; anything else the server rejects as
/// `unsupported_photo`.
DioMediaType photoType(String name) => DioMediaType(
  'image',
  switch (name.split('.').last.toLowerCase()) {
    'jpg' || 'jpeg' => 'jpeg',
    final ext => ext,
  },
);

/// An input needs the number and the current of every connector: a station
/// without them can't be re-sent → [ValidationFailure].
StationDraft stationDraftFromApi(api.AdminStation s) => StationDraft(
  enabled: s.enabled,
  stationNo: s.stationNo,
  name: s.name,
  address: s.address,
  lat: s.lat,
  lon: s.lon,
  ocppId: s.ocppId,
  partnerId: s.partnerId,
  partnerRateBp: s.partnerRateBp,
  pricePerKwh: s.tariff.pricePerKwh,
  idleFeePerMinute: s.tariff.idleFeePerMinute,
  barrierPhones: s.barrierPhones,
  connectors: [
    for (final c in s.connectors)
      ConnectorDraft(
        number: c.ocppConnectorId ?? (throw const ValidationFailure()),
        type: _type(c.type),
        dc: switch (c.currentType) {
          api.ConnectorCurrentTypeEnum.AC => false,
          api.ConnectorCurrentTypeEnum.DC => true,
          null => throw const ValidationFailure(),
        },
        powerKw: c.powerKw,
      ),
  ],
);

api.StationInput stationInputOf(StationDraft d) => api.StationInput(
  enabled: d.enabled,
  stationNo: d.stationNo,
  name: d.name,
  address: d.address,
  lat: d.lat,
  lon: d.lon,
  ocppId: d.ocppId,
  partnerId: d.partnerId,
  partnerRateBp: d.partnerRateBp,
  tariff: api.Tariff(
    pricePerKwh: d.pricePerKwh,
    idleFeePerMinute: d.idleFeePerMinute,
  ),
  barrierPhones: d.barrierPhones,
  connectors: [
    for (final c in d.connectors)
      api.ConnectorInput(
        ocppConnectorId: c.number,
        type: switch (c.type) {
          ConnectorType.ccs2 => api.ConnectorType.CCS2,
          ConnectorType.type2 => api.ConnectorType.TYPE2,
          ConnectorType.gbt => api.ConnectorType.GBT,
          ConnectorType.chademo => api.ConnectorType.CHADEMO,
        },
        currentType: c.dc
            ? api.ConnectorInputCurrentTypeEnum.DC
            : api.ConnectorInputCurrentTypeEnum.AC,
        powerKw: c.powerKw,
      ),
  ],
);

/// `AdminStation` → a list row; `activeSessions` get their connector's
/// `ocppConnectorId` by `connectorId`.
AdminStation adminStationFromApi(api.AdminStation s) => AdminStation(
  id: s.id,
  number: s.number,
  name: s.name,
  address: s.address,
  maxPowerKw: s.maxPowerKw.round(),
  pricePerKwh: s.tariff.pricePerKwh,
  partnerId: s.partnerId,
  partnerName: s.partnerName,
  partnerRateBp: s.partnerRateBp,
  barrierPhones: s.barrierPhones,
  idleFeePerMinute: s.tariff.idleFeePerMinute ?? 0,
  ocppId: s.ocppId,
  photos: s.photos ?? const [],
  activeCharges: [
    for (final a in s.activeSessions)
      ActiveCharge(
        connector: s.connectors
            .where((c) => c.id == a.connectorId)
            .firstOrNull
            ?.ocppConnectorId,
        startedAt: a.startedAt,
      ),
  ],
  live: StationLive(
    id: s.id,
    online: s.online,
    enabled: s.enabled,
    availableConnectors: s.availableConnectors,
    totalConnectors: s.totalConnectors,
    connectors: [for (final c in s.connectors) _connector(c)],
  ),
);

/// `station.status` payload (a whole `StationSummary`) → live fields.
StationLive liveFromJson(Object? json) {
  final s = api.StationSummary.fromJson(json! as Map<String, dynamic>);
  return StationLive(
    id: s.id,
    online: s.online,
    enabled: s.enabled,
    availableConnectors: s.availableConnectors,
    totalConnectors: s.totalConnectors,
    connectors: [for (final c in s.connectors) _connector(c)],
  );
}

AdminConnector _connector(api.Connector c) => AdminConnector(
  id: c.id,
  number: c.ocppConnectorId,
  type: _type(c.type),
  powerKw: c.powerKw.round(),
  dc: c.currentType == null
      ? null
      : c.currentType == api.ConnectorCurrentTypeEnum.DC,
  status: _status(c.status),
);

ConnectorStatus _status(api.ConnectorStatus s) => switch (s) {
  api.ConnectorStatus.available => ConnectorStatus.available,
  api.ConnectorStatus.occupied => ConnectorStatus.occupied,
  api.ConnectorStatus.charging => ConnectorStatus.charging,
  api.ConnectorStatus.faulted => ConnectorStatus.faulted,
  api.ConnectorStatus.unavailable => ConnectorStatus.unavailable,
  api.ConnectorStatus.offline => ConnectorStatus.offline,
};

ConnectorType _type(api.ConnectorType t) => switch (t) {
  api.ConnectorType.CCS2 => ConnectorType.ccs2,
  api.ConnectorType.TYPE2 => ConnectorType.type2,
  api.ConnectorType.GBT => ConnectorType.gbt,
  api.ConnectorType.CHADEMO => ConnectorType.chademo,
};

StationCharge _stationCharge(api.AdminSession s) => (
  charge: UserCharge(
    id: s.id,
    stationId: s.stationId,
    connectorId: s.connectorId,
    startedAt: almatyTime(s.startedAt),
    endedAt: switch (s.endedAt) {
      final at? => almatyTime(at),
      null => null,
    },
    energyWh: s.energyWh ?? 0,
    cost: s.cost ?? 0,
    socPercent: s.socPercent,
    state: switch (s.status) {
      api.SessionStatus.completed => ChargeState.completed,
      api.SessionStatus.failed => ChargeState.interrupted,
      _ => ChargeState.active,
    },
  ),
  client: switch (s.client) {
    final c? => (id: c.id, title: c.name ?? formatPhone(c.phone)),
    null => null,
  },
);
