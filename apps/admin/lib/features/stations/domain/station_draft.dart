import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_core/zeus_core.dart';

/// A partner a station can belong to, by the company name, else the phone.
typedef StationPartner = ({String id, String name});

/// A connector as the form sends it (`ConnectorInput`).
class ConnectorDraft {
  const ConnectorDraft({
    required this.number,
    required this.type,
    required this.dc,
    required this.powerKw,
  });

  /// `ocppConnectorId`: the server matches connectors by it.
  final int number;
  final ConnectorType type;
  final bool dc;

  /// Exactly as the server has it, unlike the rounded one of the list.
  final num powerKw;
}

/// The whole station as `POST` and `PUT` take it (`StationInput`).
class StationDraft {
  const StationDraft({
    required this.enabled,
    required this.stationNo,
    required this.name,
    required this.address,
    required this.lat,
    required this.lon,
    required this.ocppId,
    required this.partnerId,
    required this.partnerRateBp,
    required this.pricePerKwh,
    required this.idleFeePerMinute,
    required this.barrierPhones,
    required this.connectors,
  });

  static const maxConnectors = 32;
  static const maxBarrierPhones = 5;

  final bool enabled;
  final int stationNo;
  final String name;
  final String? address;
  final num lat;
  final num lon;
  final String ocppId;

  /// Null — a ZEUS station, [partnerRateBp] is null then too.
  final String? partnerId;
  final int? partnerRateBp;

  /// Tiyn.
  final int pricePerKwh;
  final int? idleFeePerMinute;

  /// Null — no barrier; empty — the number comes later.
  final List<String>? barrierPhones;
  final List<ConnectorDraft> connectors;

  StationDraft withEnabled({required bool enabled}) => StationDraft(
    enabled: enabled,
    stationNo: stationNo,
    name: name,
    address: address,
    lat: lat,
    lon: lon,
    ocppId: ocppId,
    partnerId: partnerId,
    partnerRateBp: partnerRateBp,
    pricePerKwh: pricePerKwh,
    idleFeePerMinute: idleFeePerMinute,
    barrierPhones: barrierPhones,
    connectors: connectors,
  );
}

/// «43.2380, 76.9450», as maps copy it; null — not a point.
({double lat, double lon})? parseCoordinates(String text) {
  final m = RegExp(
    r'^(-?\d{1,2}(?:\.\d+)?)\s*[,;\s]\s*(-?\d{1,3}(?:\.\d+)?)$',
  ).firstMatch(text.trim());
  if (m == null) return null;
  final lat = double.parse(m[1]!);
  final lon = double.parse(m[2]!);
  return lat.abs() > 90 || lon.abs() > 180 ? null : (lat: lat, lon: lon);
}

/// «12,25» % → 1225 basis points, without floats; null — not 0…100.
int? parseRate(String text) {
  final m = RegExp(r'^(\d{1,3})(?:[.,](\d{1,2}))?$').firstMatch(text.trim());
  if (m == null) return null;
  final bp = int.parse(m[1]!) * 100 + int.parse((m[2] ?? '').padRight(2, '0'));
  return bp > 10000 ? null : bp;
}

/// «120» or «7,4» kW; null — not above 0 and up to 1000.
num? parsePower(String text) {
  final kw = num.tryParse(text.trim().replaceAll(',', '.'));
  return kw == null || !kw.isFinite || kw <= 0 || kw > 1000 ? null : kw;
}

/// +7 numbers split by commas, none → empty; null — one of them is wrong or
/// there are too many.
List<String>? parseBarrierPhones(String text) {
  final phones = [
    for (final part in text.split(RegExp('[,;\n]')))
      if (part.trim().isNotEmpty) parsePhone(part),
  ];
  return phones.any((p) => p == null || !p.startsWith('+7')) ||
          phones.length > StationDraft.maxBarrierPhones
      ? null
      : phones.nonNulls.toSet().toList();
}

bool isOcppId(String text) => RegExp(r'^[A-Za-z0-9_.-]{1,48}$').hasMatch(text);

/// The lowest number no connector has.
int freeConnectorNumber(Iterable<int> taken) {
  var n = 1;
  while (taken.contains(n)) {
    n++;
  }
  return n;
}
