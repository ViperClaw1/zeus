/// A station sticker QR: `https://<host>/s/<stationId>[?c=<ocppConnectorId>]`
/// (assumption, spec charging-session «Формат QR»). The host is not checked
/// while the domain is not bought: an unknown id just answers 404.
typedef StationQr = ({String stationId, int? connector});

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  caseSensitive: false,
);

/// null — not a ZEUS station QR.
StationQr? parseStationQr(String raw) {
  final uri = Uri.tryParse(raw.trim());
  if (uri == null || uri.scheme != 'https') return null;
  final path = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (path.length != 2 || path[0] != 's' || !_uuid.hasMatch(path[1])) {
    return null;
  }
  final c = uri.queryParameters['c'];
  final connector = c == null ? null : int.tryParse(c);
  if (c != null && (connector == null || connector < 1 || connector > 32)) {
    return null;
  }
  return (stationId: path[1].toLowerCase(), connector: connector);
}
