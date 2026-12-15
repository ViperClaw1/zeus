import 'package:zeus_mobile/features/stations/domain/station.dart';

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

/// The connector a scanned QR starts on, straight to the limit screen
/// (customer, 2026-12-15: docs/design.md, question 9): the one from the QR
/// if it is free, else the only free one. null — nothing to start on without
/// a choice (offline station, connector busy, several or no free ones): the
/// station card opens instead.
StationConnector? qrStartConnector(Station s, int? connector) {
  if (!s.online) return null;
  final free = s.connectors.where((c) => c.isAvailable).toList();
  if (connector != null) {
    return free.where((c) => c.ocppConnectorId == connector).firstOrNull;
  }
  return free.length == 1 ? free.single : null;
}
