import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_admin/features/stations/data/stations_repository.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';

void main() {
  Map<String, dynamic> json({int? idleFee, String? partnerName}) => {
    'id': 's1',
    'number': 'ZEUS #24',
    'name': 'Манаса',
    'lat': 43.23,
    'lon': 76.9,
    'online': true,
    'enabled': true,
    'maxPowerKw': 120,
    'availableConnectors': 1,
    'totalConnectors': 2,
    'connectors': [
      {
        'id': 'c1',
        'ocppConnectorId': 1,
        'type': 'CCS2',
        'powerKw': 120,
        'status': 'charging',
      },
      {'id': 'c2', 'type': 'CCS2', 'powerKw': 120, 'status': 'available'},
    ],
    'tariff': {'pricePerKwh': 1950, 'idleFeePerMinute': ?idleFee},
    'barrierPhones': null,
    'stationNo': 24,
    'ocppId': 'SIM-1',
    'partnerId': partnerName == null ? null : 'p1',
    'partnerName': partnerName,
    'partnerRateBp': null,
    'activeSessions': [
      {'id': 'x1', 'connectorId': 'c1', 'startedAt': '2026-12-18T10:00:00Z'},
      {'id': 'x2', 'connectorId': 'c2', 'startedAt': '2026-12-18T10:05:00Z'},
    ],
  };

  test('charges get the connector number; none reported → null', () {
    final s = adminStationFromApi(api.AdminStation.fromJson(json()));
    expect(s.activeCharges.map((c) => c.connector), [1, null]);
    expect(s.activeCharges.first.startedAt, DateTime.utc(2026, 12, 18, 10));
  });

  test('partner name; idle fee only when above zero', () {
    final s = adminStationFromApi(
      api.AdminStation.fromJson(json(idleFee: 2000, partnerName: 'Вольт')),
    );
    expect((s.partnerName, s.idleFee), ('Вольт', true));
    expect(
      adminStationFromApi(api.AdminStation.fromJson(json(idleFee: 0))).idleFee,
      isFalse,
    );
    expect(
      adminStationFromApi(api.AdminStation.fromJson(json())).idleFee,
      false,
    );
  });

  test('a draft goes back as the same station, power not rounded', () {
    final j = json(idleFee: 2000, partnerName: 'Вольт')
      ..['partnerRateBp'] = 4000
      ..['barrierPhones'] = ['+77001234567']
      ..['connectors'] = [
        {
          'id': 'c1',
          'ocppConnectorId': 1,
          'type': 'TYPE2',
          'currentType': 'AC',
          'powerKw': 7.4,
          'status': 'available',
        },
      ];
    final draft = stationDraftFromApi(api.AdminStation.fromJson(j));
    final input = stationInputOf(draft.withEnabled(enabled: false)).toJson();
    expect(input, {
      'enabled': false,
      'stationNo': 24,
      'name': 'Манаса',
      'lat': 43.23,
      'lon': 76.9,
      'ocppId': 'SIM-1',
      'partnerId': 'p1',
      'partnerRateBp': 4000,
      'tariff': {'pricePerKwh': 1950, 'idleFeePerMinute': 2000},
      'barrierPhones': ['+77001234567'],
      'connectors': [
        {
          'ocppConnectorId': 1,
          'type': 'TYPE2',
          'currentType': 'AC',
          'powerKw': 7.4,
        },
      ],
    });
  });

  test('a connector without a number or a current is not re-sent', () {
    expect(
      () => stationDraftFromApi(api.AdminStation.fromJson(json())),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('photo type by the extension', () {
    expect(photoType('a.JPG').mimeType, 'image/jpeg');
    expect(photoType('b.png').mimeType, 'image/png');
    expect(photoType('c.webp').mimeType, 'image/webp');
  });
}
