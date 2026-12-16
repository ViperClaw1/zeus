import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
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
        enabled: true,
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

  test('disabled in the admin → «Недоступна», like no link', () {
    api.StationSummary summary({required bool online, required bool enabled}) =>
        api.StationSummary(
          id: 's1',
          number: 'ZEUS #24',
          name: 'Манаса',
          lat: 43.23,
          lon: 76.9,
          online: online,
          enabled: enabled,
          maxPowerKw: 60,
          availableConnectors: 0,
          totalConnectors: 1,
          connectors: [dto(status: api.ConnectorStatus.unavailable)],
        );
    final disabled = stationFromApi(summary(online: true, enabled: false));
    expect(disabled.online, isFalse);
    expect(disabled.marker, StationMarker.offline);
    expect(stationFromApi(summary(online: true, enabled: true)).online, isTrue);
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

  test('GET /stations/{id} → details: photos, tariff in tiyn, 404', () async {
    final repo = StationsRepository(
      FakeStationsApi(
        api.Station(
          id: 's1',
          number: 'ZEUS #24',
          name: 'Манаса',
          lat: 43.23,
          lon: 76.9,
          online: true,
          enabled: true,
          maxPowerKw: 60,
          availableConnectors: 1,
          totalConnectors: 1,
          connectors: [dto()],
          photos: ['https://cdn.example/1.jpg'],
          tariff: api.Tariff(pricePerKwh: 1950),
          barrierPhones: ['+77001234567'],
        ),
      ),
    );
    final d = await repo.details('s1');
    expect(d.station.connectors.single.type, ConnectorType.ccs2);
    expect(d.photos, ['https://cdn.example/1.jpg']);
    expect(d.pricePerKwh, 1950);
    expect(d.barrierPhones, ['+77001234567']);

    await expectLater(
      StationsRepository(FakeStationsApi(null)).details('gone'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}

/// `getStation` answers [station], or 404 when it is null.
class FakeStationsApi implements api.StationsApi {
  FakeStationsApi(this.station);

  final api.Station? station;

  @override
  Future<Response<api.Station>> getStation({
    required String stationId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final options = RequestOptions(path: '/stations/$stationId');
    final s = station;
    if (s == null) {
      throw DioException.badResponse(
        statusCode: 404,
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 404),
      );
    }
    return Response(requestOptions: options, data: s);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
