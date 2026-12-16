/// Pin colour on the map (Figma «Карта · масштабы»).
enum StationMarker { available, busy, offline }

/// Connector plug (`ConnectorType` in the API).
enum ConnectorType {
  ccs2('CCS2'),
  type2('Type 2'),
  gbt('GB/T'),
  chademo('CHAdeMO');

  const ConnectorType(this.label);

  /// Standard name, the same in every language.
  final String label;
}

/// `ConnectorStatus` in the API. The station being offline makes all of its
/// connectors [offline] (decided by the backend).
enum ConnectorStatus {
  available,
  occupied,
  charging,
  faulted,
  unavailable,
  offline,
}

/// A connector of a station: what the map filters and the station card need.
class StationConnector {
  const StationConnector({
    required this.id,
    required this.type,
    required this.powerKw,
    required this.isDc,
    required this.status,
    this.ocppConnectorId,
  });

  final String id;

  /// Number on the station («Порт #1»); matches a QR with a connector.
  final int? ocppConnectorId;
  final ConnectorType type;
  final int powerKw;
  final bool isDc;
  final ConnectorStatus status;

  bool get isAvailable => status == ConnectorStatus.available;
}

/// A station on the map (`StationSummary` in the API).
class Station {
  const Station({
    required this.id,
    required this.number,
    required this.name,
    required this.lat,
    required this.lon,
    required this.online,
    required this.maxPowerKw,
    required this.availableConnectors,
    required this.totalConnectors,
    required this.connectors,
    this.address,
  });

  final String id;
  final String number;
  final String name;
  final String? address;
  final double lat;
  final double lon;

  /// Connected (no heartbeat for > 2 min → offline) and not disabled in the
  /// admin; false → «Недоступна», no start.
  final bool online;
  final int maxPowerKw;
  final int availableConnectors;
  final int totalConnectors;

  /// Full list, also in `station.status` events: the client filters the map
  /// by them (spec stations-map).
  final List<StationConnector> connectors;

  StationMarker get marker => !online
      ? StationMarker.offline
      : availableConnectors > 0
      ? StationMarker.available
      : StationMarker.busy;

  /// Route from the user's location in the 2GIS app, or the web if it is not
  /// installed (universal link). No in-app routing: plan §7.
  Uri get dgisRouteUri =>
      Uri.parse('https://2gis.kz/almaty/directions/points/%7C$lon%2C$lat');
}

/// The full station card (`GET /stations/{id}`): the summary plus photos and
/// the tariff. [station] is swapped for the live one from the map list, so
/// connector statuses follow WS without another request.
class StationDetails {
  const StationDetails({
    required this.station,
    required this.photos,
    required this.pricePerKwh,
    this.barrierPhones,
  });

  final Station station;

  /// Public URLs.
  final List<String> photos;

  /// Tiyn per kWh.
  final int pricePerKwh;

  /// A call opens the barrier at the entrance. null — no barrier (no
  /// button); empty — there is one, the number is not known yet.
  final List<String>? barrierPhones;

  StationDetails withLive(Station live) => StationDetails(
    station: live,
    photos: photos,
    pricePerKwh: pricePerKwh,
    barrierPhones: barrierPhones,
  );
}

/// The connector to charge from: the one the user [picked] while it is still
/// free, else the only free one. A pick that went busy drops by itself.
StationConnector? selectedConnector(Station s, String? picked) {
  final free = [
    if (s.online)
      for (final c in s.connectors)
        if (c.isAvailable) c,
  ];
  for (final c in free) {
    if (c.id == picked) return c;
  }
  return free.length == 1 ? free.single : null;
}
