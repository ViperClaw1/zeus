import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zeus_admin/app/providers.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

final stationsRepositoryProvider = Provider<StationsRepository>(
  (ref) => StationsRepository(ref.watch(zeusApiProvider).getAdminApi()),
);

/// Station's answer to a remote command (`CommandOutcome`).
enum CommandResult { accepted, rejected, failed }

/// Wraps the generated AdminApi; every error leaves as [AppFailure].
class StationsRepository {
  StationsRepository(this._api);

  final api.AdminApi _api;

  // ponytail: the whole network in one call — one city, a few dozen
  // stations; server paging when it reaches hundreds.
  Future<List<AdminStation>> list() async {
    try {
      final res = await _api.listAdminStations();
      return [for (final s in res.data ?? const <api.AdminStation>[]) _map(s)];
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  /// Soft Reset; the server waits up to 40 s for the station.
  Future<({CommandResult result, String? reason})> reset(String id) async {
    try {
      final o = (await _api.resetStation(stationId: id)).data!;
      return (
        result: switch (o.status) {
          api.CommandOutcomeStatusEnum.accepted => CommandResult.accepted,
          api.CommandOutcomeStatusEnum.rejected => CommandResult.rejected,
          api.CommandOutcomeStatusEnum.failed => CommandResult.failed,
        },
        reason: o.reason,
      );
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  /// «Вкл»: the contract has no PATCH, so the fresh station is read and
  /// `PUT` back whole with another `enabled` (admin-panel.md).
  Future<AdminStation> setEnabled(String id, {required bool enabled}) async {
    try {
      final s = (await _api.getAdminStation(stationId: id)).data!;
      final res = await _api.updateStation(
        stationId: id,
        stationInput: _input(s, enabled: enabled),
      );
      return _map(res.data!);
    } on Object catch (e) {
      throw AppFailure.from(e);
    }
  }

  static api.StationInput _input(api.AdminStation s, {required bool enabled}) =>
      api.StationInput(
        enabled: enabled,
        stationNo: s.stationNo,
        name: s.name,
        address: s.address,
        lat: s.lat,
        lon: s.lon,
        ocppId: s.ocppId,
        partnerId: s.partnerId,
        partnerRateBp: s.partnerRateBp,
        tariff: s.tariff,
        barrierPhones: s.barrierPhones,
        connectors: [
          for (final c in s.connectors)
            api.ConnectorInput(
              // An input needs both; a station without them can't be re-sent.
              ocppConnectorId:
                  c.ocppConnectorId ?? (throw const ValidationFailure()),
              type: c.type,
              currentType: switch (c.currentType) {
                api.ConnectorCurrentTypeEnum.AC =>
                  api.ConnectorInputCurrentTypeEnum.AC,
                api.ConnectorCurrentTypeEnum.DC =>
                  api.ConnectorInputCurrentTypeEnum.DC,
                null => throw const ValidationFailure(),
              },
              powerKw: c.powerKw,
            ),
        ],
      );

  static AdminStation _map(api.AdminStation s) => AdminStation(
    id: s.id,
    number: s.number,
    name: s.name,
    address: s.address,
    maxPowerKw: s.maxPowerKw.round(),
    pricePerKwh: s.tariff.pricePerKwh,
    partnerId: s.partnerId,
    hasBarrier: s.barrierPhones != null,
    live: StationLive(
      id: s.id,
      online: s.online,
      enabled: s.enabled,
      availableConnectors: s.availableConnectors,
      totalConnectors: s.totalConnectors,
      connectors: [for (final c in s.connectors) _connector(c)],
    ),
  );
}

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
  number: c.ocppConnectorId,
  type: switch (c.type) {
    api.ConnectorType.CCS2 => ConnectorType.ccs2,
    api.ConnectorType.TYPE2 => ConnectorType.type2,
    api.ConnectorType.GBT => ConnectorType.gbt,
    api.ConnectorType.CHADEMO => ConnectorType.chademo,
  },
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
