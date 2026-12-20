/// `ConnectorStatus` in the API.
enum PartnerConnectorStatus {
  available,
  occupied,
  charging,
  faulted,
  unavailable,
  offline,
}

class PartnerConnector {
  const PartnerConnector({
    required this.id,
    required this.number,
    required this.type,
    required this.powerKw,
    required this.status,
  });

  final String id;

  /// Number on the station.
  final int? number;

  /// Standard name, the same in every language: «CCS2».
  final String type;
  final int powerKw;
  final PartnerConnectorStatus status;
}

/// One state for the pill, the most important first.
enum PartnerStationState { disabled, offline, charging, online }

/// A partner's own station (`StationSummary`).
class PartnerStation {
  const PartnerStation({
    required this.id,
    required this.number,
    required this.address,
    required this.online,
    required this.enabled,
    required this.maxPowerKw,
    required this.connectors,
  });

  final String id;

  /// «ZEUS #24».
  final String number;

  /// The name when no address is set.
  final String address;
  final bool online;

  /// Switched off by ZEUS in the admin.
  final bool enabled;
  final int maxPowerKw;
  final List<PartnerConnector> connectors;

  PartnerStationState get state => !enabled
      ? PartnerStationState.disabled
      : !online
      ? PartnerStationState.offline
      : charging > 0
      ? PartnerStationState.charging
      : PartnerStationState.online;

  int get charging => _count(PartnerConnectorStatus.charging);
  int get free => _count(PartnerConnectorStatus.available);

  int _count(PartnerConnectorStatus s) =>
      connectors.where((c) => c.status == s).length;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return number.toLowerCase().contains(q) ||
        address.toLowerCase().contains(q);
  }
}

/// `GET /partner/stations/{id}`: the station, its photos and the price.
class PartnerStationCard {
  const PartnerStationCard({
    required this.station,
    required this.photos,
    required this.pricePerKwh,
  });

  final PartnerStation station;

  /// Public URLs.
  final List<String> photos;

  /// Tiyn.
  final int pricePerKwh;
}

/// A charge on the partner's station: no client data in it.
class PartnerSession {
  const PartnerSession({
    required this.id,
    required this.connectorId,
    required this.startedAt,
    required this.active,
    this.endedAt,
    this.energyWh = 0,
    this.cost = 0,
  });

  final String id;
  final String connectorId;

  /// Almaty wall time, like [endedAt].
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool active;
  final int energyWh;

  /// Tiyn.
  final int cost;

  /// Ended without a charge.
  bool get empty => !active && energyWh == 0 && cost == 0;
}

/// The station's answer to a Reset.
enum ResetResult { accepted, rejected, failed }
