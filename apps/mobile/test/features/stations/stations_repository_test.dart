import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_mobile/features/stations/data/stations_repository.dart';
import 'package:zeus_mobile/features/stations/domain/station.dart';

void main() {
  api.Connector dto({
    api.ConnectorType type = api.ConnectorType.CCS2,
    api.ConnectorCurrentTypeEnum? current = api.ConnectorCurrentTypeEnum.DC,
    api.ConnectorStatus status = api.ConnectorStatus.available,
  }) => api.Connector(
    id: 'c1',
    ocppConnectorId: 2,
    type: type,
    powerKw: 59.6,
    currentType: current,
    status: status,
  );

  test('summary with connectors → domain station', () {
    final s = stationFromApi(
      api.StationSummary(
        id: 's1',
        number: 'ZEUS #24',
        name: 'Манаса',
        lat: 43.23,
        lon: 76.9,
        online: true,
        maxPowerKw: 60,
        availableConnectors: 1,
        totalConnectors: 2,
        connectors: [
          dto(),
          dto(
            type: api.ConnectorType.TYPE2,
            current: api.ConnectorCurrentTypeEnum.AC,
            status: api.ConnectorStatus.occupied,
          ),
        ],
      ),
    );

    expect(s.connectors, hasLength(2));
    final ccs = s.connectors.first;
    expect(
      (ccs.id, ccs.ocppConnectorId, ccs.type, ccs.powerKw, ccs.isDc),
      ('c1', 2, ConnectorType.ccs2, 60, true),
    );
    expect(ccs.isAvailable, isTrue);
    expect(s.connectors.last.isDc, isFalse);
    expect(s.connectors.last.status, ConnectorStatus.occupied);
  });

  test('every API type and status has a domain value', () {
    for (final t in api.ConnectorType.values) {
      expect(connectorFromApi(dto(type: t)).type.name, t.value.toLowerCase());
    }
    for (final st in api.ConnectorStatus.values) {
      expect(connectorFromApi(dto(status: st)).status.name, st.value);
    }
  });

  test('no current type → not DC (never counted as fast)', () {
    expect(connectorFromApi(dto(current: null)).isDc, isFalse);
  });
}
