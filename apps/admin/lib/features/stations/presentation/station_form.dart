import 'package:flutter/widgets.dart';
import 'package:zeus_admin/features/stations/domain/admin_station.dart';
import 'package:zeus_admin/features/stations/domain/station_draft.dart';
import 'package:zeus_core/zeus_core.dart';

/// What is typed into a connector row.
class ConnectorForm {
  ConnectorForm({
    required this.number,
    this.type = ConnectorType.ccs2,
    this.dc = true,
    num? powerKw,
  }) : power = TextEditingController(text: powerKw == null ? '' : '$powerKw');

  final int number;
  ConnectorType type;
  bool dc;
  final TextEditingController power;

  /// Type 2 posts are AC, the rest are DC; the current can be changed after.
  void choose(ConnectorType value) {
    type = value;
    dc = value != ConnectorType.type2;
  }
}

/// What is typed into the station form: one for the edit dialog and all steps
/// of the new station. The dialog rebuilds itself on a change.
class StationForm {
  /// [from] null — a new station with one connector.
  StationForm([StationDraft? from])
    : enabled = from?.enabled ?? true,
      partnerId = from?.partnerId,
      barrier = from?.barrierPhones != null,
      no = TextEditingController(text: from == null ? '' : '${from.stationNo}'),
      name = TextEditingController(text: from?.name),
      address = TextEditingController(text: from?.address),
      point = TextEditingController(
        text: from == null ? '' : '${from.lat}, ${from.lon}',
      ),
      rate = TextEditingController(text: _hundredths(from?.partnerRateBp)),
      price = TextEditingController(text: _hundredths(from?.pricePerKwh)),
      idleFee = TextEditingController(
        // 0 is the same as none.
        text: from?.idleFeePerMinute == 0
            ? ''
            : _hundredths(from?.idleFeePerMinute),
      ),
      ocppId = TextEditingController(text: from?.ocppId),
      phones = TextEditingController(
        text: from?.barrierPhones?.map(formatPhone).join(', '),
      ),
      connectors = [
        if (from == null)
          ConnectorForm(number: 1)
        else
          for (final c in from.connectors)
            ConnectorForm(
              number: c.number,
              type: c.type,
              dc: c.dc,
              powerKw: c.powerKw,
            ),
      ];

  bool enabled;

  /// Null — ZEUS.
  String? partnerId;
  bool barrier;
  final TextEditingController no;
  final TextEditingController name;
  final TextEditingController address;
  final TextEditingController point;
  final TextEditingController rate;
  final TextEditingController price;
  final TextEditingController idleFee;
  final TextEditingController ocppId;
  final TextEditingController phones;
  final List<ConnectorForm> connectors;

  /// 1950 tiyn → «19,5», 5000 bp → «50».
  static String _hundredths(int? value) {
    if (value == null) return '';
    final rest = (value % 100).toString().padLeft(2, '0');
    final text = '${value ~/ 100},$rest';
    return text.replaceFirst(RegExp(r',?0+$'), '');
  }

  int? get stationNo {
    final n = int.tryParse(no.text.trim());
    // PostgreSQL `integer`.
    return n == null || n < 1 || n > 0x7fffffff ? null : n;
  }

  bool get rateReady => partnerId == null || parseRate(rate.text) != null;

  /// Empty is fine: there is no fee.
  bool get idleFeeReady =>
      idleFee.text.trim().isEmpty || parseTenge(idleFee.text) != null;

  bool get phonesReady => !barrier || parseBarrierPhones(phones.text) != null;

  bool get basicReady =>
      stationNo != null &&
      name.text.trim().isNotEmpty &&
      parseCoordinates(point.text) != null &&
      rateReady;

  bool get connectorsReady =>
      connectors.isNotEmpty &&
      connectors.every((c) => parsePower(c.power.text) != null) &&
      parseTenge(price.text) != null &&
      idleFeeReady;

  bool get connectionReady => isOcppId(ocppId.text.trim()) && phonesReady;

  bool get ready => basicReady && connectorsReady && connectionReady;

  void addConnector() {
    final last = connectors.lastOrNull;
    connectors.add(
      // Usually one more of the same.
      ConnectorForm(
        number: freeConnectorNumber(connectors.map((c) => c.number)),
        type: last?.type ?? ConnectorType.ccs2,
        dc: last?.dc ?? true,
        powerKw: last == null ? null : parsePower(last.power.text),
      ),
    );
  }

  /// Only when [ready].
  StationDraft get draft {
    final at = parseCoordinates(point.text)!;
    final where = address.text.trim();
    return StationDraft(
      enabled: enabled,
      stationNo: stationNo!,
      name: name.text.trim(),
      address: where.isEmpty ? null : where,
      lat: at.lat,
      lon: at.lon,
      ocppId: ocppId.text.trim(),
      partnerId: partnerId,
      partnerRateBp: partnerId == null ? null : parseRate(rate.text),
      pricePerKwh: parseTenge(price.text)!,
      idleFeePerMinute: parseTenge(idleFee.text),
      barrierPhones: barrier ? parseBarrierPhones(phones.text) : null,
      connectors: [
        for (final c in connectors)
          ConnectorDraft(
            number: c.number,
            type: c.type,
            dc: c.dc,
            powerKw: parsePower(c.power.text)!,
          ),
      ],
    );
  }

  void dispose() {
    for (final c in [
      no,
      name,
      address,
      point,
      rate,
      price,
      idleFee,
      ocppId,
      phones,
      for (final c in connectors) c.power,
    ]) {
      c.dispose();
    }
  }
}
