/// Pin colour on the map (Figma «Карта · масштабы»).
enum StationMarker { available, busy, offline }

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
    this.address,
  });

  final String id;
  final String number;
  final String name;
  final String? address;
  final double lat;
  final double lon;

  /// Decided by the backend: no heartbeat for > 2 min → offline.
  final bool online;
  final int maxPowerKw;
  final int availableConnectors;
  final int totalConnectors;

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
