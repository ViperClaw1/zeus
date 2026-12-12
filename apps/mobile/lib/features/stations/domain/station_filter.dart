import 'package:zeus_mobile/features/stations/domain/station.dart';

/// «Быстрая»: DC from this power (spec stations-map).
const fastMinKw = 50;

/// Map filter chips. Empty → every station. Otherwise a station passes if
/// one connector is at once free, of a chosen type (OR between types) and,
/// with [fast], DC ≥ [fastMinKw] (AND). An offline station never passes.
class StationFilter {
  const StationFilter({this.types = const {}, this.fast = false});

  final Set<ConnectorType> types;
  final bool fast;

  bool get isEmpty => types.isEmpty && !fast;

  bool passes(Station s) =>
      isEmpty ||
      s.online &&
          s.connectors.any(
            (c) =>
                c.isAvailable &&
                (types.isEmpty || types.contains(c.type)) &&
                (!fast || (c.isDc && c.powerKw >= fastMinKw)),
          );

  StationFilter toggle(ConnectorType type) => StationFilter(
    types: types.contains(type) ? ({...types}..remove(type)) : {...types, type},
    fast: fast,
  );

  StationFilter toggleFast() => StationFilter(types: types, fast: !fast);
}

/// Case-insensitive substring of number, name or address; «ё» = «е».
bool matchesQuery(Station s, String query) {
  String norm(String v) => v.toLowerCase().replaceAll('ё', 'е');
  final q = norm(query.trim());
  return q.isEmpty ||
      [s.number, s.name, s.address ?? ''].any((f) => norm(f).contains(q));
}
