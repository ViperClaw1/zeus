import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_api/zeus_api.dart' as api;
import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/features/partner/data/partner_repository.dart';
import 'package:zeus_mobile/features/partner/domain/partner_station.dart';

/// Answers with [body] and [status]; keeps the last request.
class _Server implements HttpClientAdapter {
  int status = 200;
  Object? body;
  late RequestOptions request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late PartnerRepository repo;

  setUp(() {
    server = _Server();
    final dio = Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = server
      ..interceptors.add(const DateQueryInterceptor());
    repo = PartnerRepository(
      api.ZeusApi(dio: dio, interceptors: const []).getPartnerApi(),
    );
  });

  Map<String, dynamic> session(String status, {String? endedAt}) => {
    'id': status,
    'stationId': 's',
    'connectorId': 'c',
    'status': status,
    'startedAt': '2026-11-20T20:30:00Z',
    'endedAt': endedAt,
  };

  test('sessions: Almaty time, active until completed or failed', () async {
    server.body = {
      'items': [
        session('charging'),
        session('failed', endedAt: '2026-11-20T21:00:00Z'),
      ],
      'nextCursor': 'n',
    };
    final page = await repo.sessions('s', cursor: 'c1');
    expect(server.request.uri.path, '/partner/stations/s/sessions');
    expect(server.request.uri.queryParameters['cursor'], 'c1');
    expect(page.next, 'n');
    final [active, failed] = page.items;
    expect(active.active, isTrue);
    expect((active.startedAt.day, active.startedAt.hour), (21, 1));
    expect(failed.empty, isTrue);
  });

  test('accruals: the month string becomes its first day', () async {
    server.body = [
      {
        'stationId': 's',
        'number': 'ZEUS #24',
        'month': '2026-11',
        'revenue': 600,
        'opex': [
          {
            'id': 'o',
            'item': 'Аренда',
            'amount': 200,
            'createdAt': '2026-11-30T00:00:00Z',
          },
        ],
        'opexTotal': 200,
        'closed': true,
        'shareBase': 400,
        'partnerRateBp': 5000,
        'partnerShare': 200,
        'closedAt': '2026-12-01T00:00:00Z',
      },
    ];
    final a = (await repo.accruals()).single;
    expect(a.month, DateTime(2026, 11));
    expect((a.share, a.opex.single.amount), (200, 200));
  });

  test('report: calendar days in the query', () async {
    server.body = null;
    await repo
        .report(from: DateTime(2026, 11), to: DateTime(2026, 11, 30))
        .then((_) {}, onError: (_) {});
    expect(server.request.uri.path, '/partner/reports.xlsx');
    expect(server.request.uri.queryParameters, {
      'from': '2026-11-01',
      'to': '2026-11-30',
    });
  });

  test('reset: every answer of the station is known', () async {
    for (final s in api.CommandOutcomeStatusEnum.values) {
      server.body = {'status': s.value};
      expect(
        await repo.reset('s'),
        ResetResult.values.byName(s.value),
      );
    }
  });

  test('a Problem becomes an AppFailure, also for a file', () async {
    server
      ..status = 409
      ..body = {
        'type': 'about:blank',
        'title': 't',
        'status': 409,
        'code': 'station_offline',
      };
    await expectLater(repo.reset('s'), throwsA(isA<StationOfflineFailure>()));
    server
      ..status = 503
      ..body = {
        'type': 'about:blank',
        'title': 't',
        'status': 503,
        'code': 'storage_unavailable',
      };
    await expectLater(
      repo.document('d'),
      throwsA(isA<StorageUnavailableFailure>()),
    );
  });
}
