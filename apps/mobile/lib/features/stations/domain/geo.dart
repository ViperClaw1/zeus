import 'dart:math';

import 'package:zeus_mobile/features/stations/domain/station.dart';

typedef LatLon = ({double lat, double lon});

/// Straight-line distance in metres (haversine). No travel time: in-app
/// routing is out of scope (plan §7).
int distanceMeters(LatLon a, LatLon b) {
  const earth = 6371000.0;
  double rad(double deg) => deg * pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLon = rad(b.lon - a.lon);
  final h =
      pow(sin(dLat / 2), 2) +
      cos(rad(a.lat)) * cos(rad(b.lat)) * pow(sin(dLon / 2), 2);
  return (2 * earth * asin(sqrt(h))).round();
}

/// The closest station with a free connector, or null if none is free.
({Station station, int meters})? nearestFree(
  Iterable<Station> stations,
  LatLon me,
) {
  ({Station station, int meters})? best;
  for (final s in stations) {
    if (!s.online || s.availableConnectors == 0) continue;
    final m = distanceMeters(me, (lat: s.lat, lon: s.lon));
    if (best == null || m < best.meters) best = (station: s, meters: m);
  }
  return best;
}
