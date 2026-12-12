import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';

/// Answers by path; records every request.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.routes);

  final Map<String, (int, Object?) Function(RequestOptions)> routes;
  final calls = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls.add(options);
    final (status, body) = routes[options.path]!(options);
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
  late TokenStorage storage;
  late FakeAdapter adapter;
  late Dio dio;
  late int expired;
  late AuthInterceptor auth;

  const tokens = {'accessToken': 'new', 'refreshToken': 'r2', 'role': 'client'};

  void setUpDio(Map<String, (int, Object?) Function(RequestOptions)> routes) {
    adapter = FakeAdapter(routes);
    final plain = Dio()..httpClientAdapter = adapter;
    dio = Dio()..httpClientAdapter = adapter;
    auth = AuthInterceptor(
      storage: storage,
      plainDio: plain,
      onSessionExpired: () => expired++,
    );
    dio.interceptors.add(auth);
  }

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    storage = TokenStorage();
    await storage.save(
      accessToken: 'old',
      refreshToken: 'r1',
      role: Role.client,
    );
    expired = 0;
  });

  (int, Object?) okIfNew(RequestOptions o) =>
      o.headers['Authorization'] == 'Bearer new'
      ? (200, {'ok': true})
      : (401, null);

  test('adds bearer token, but not to /auth calls', () async {
    setUpDio({
      '/wallet': (_) => (200, {}),
      '/auth/otp': (_) => (204, null),
    });
    await dio.get<dynamic>('/wallet');
    await dio.post<dynamic>('/auth/otp');
    expect(adapter.calls[0].headers['Authorization'], 'Bearer old');
    expect(adapter.calls[1].headers['Authorization'], isNull);
  });

  test('401 → refresh once → retry with new token', () async {
    setUpDio({'/wallet': okIfNew, '/auth/refresh': (_) => (200, tokens)});
    final res = await dio.get<dynamic>('/wallet');
    expect(res.statusCode, 200);
    expect(storage.accessToken, 'new');
    expect(await storage.readRefreshToken(), 'r2');
    expect(expired, 0);
  });

  test(
    'parallel 401s share one refresh (refresh token is single-use)',
    () async {
      setUpDio({'/wallet': okIfNew, '/auth/refresh': (_) => (200, tokens)});
      await Future.wait([
        dio.get<dynamic>('/wallet'),
        dio.get<dynamic>('/wallet'),
      ]);
      expect(
        adapter.calls.where((c) => c.path == '/auth/refresh'),
        hasLength(1),
      );
    },
  );

  test('rejected refresh → session cleared, onSessionExpired', () async {
    setUpDio({'/wallet': okIfNew, '/auth/refresh': (_) => (401, null)});
    await expectLater(
      dio.get<dynamic>('/wallet'),
      throwsA(isA<DioException>()),
    );
    expect(expired, 1);
    expect(await storage.readRefreshToken(), isNull);
    expect(storage.accessToken, isNull);
  });

  test('refresh fails on server error → session kept', () async {
    setUpDio({'/wallet': okIfNew, '/auth/refresh': (_) => (500, null)});
    await expectLater(
      dio.get<dynamic>('/wallet'),
      throwsA(isA<DioException>()),
    );
    expect(expired, 0);
    expect(await storage.readRefreshToken(), 'r1');
  });

  group('freshAccessToken (realtime socket)', () {
    test('current token as is; rejected or missing → refresh', () async {
      setUpDio({'/auth/refresh': (_) => (200, tokens)});
      expect(await auth.freshAccessToken(), 'old');
      expect(adapter.calls, isEmpty);
      expect(await auth.freshAccessToken(rejected: 'old'), 'new');
      storage.accessToken = null; // cold start: memory only
      expect(await auth.freshAccessToken(), 'new');
      expect(adapter.calls, hasLength(2));
    });

    test('shares one refresh with a parallel 401', () async {
      setUpDio({'/wallet': okIfNew, '/auth/refresh': (_) => (200, tokens)});
      final results = await Future.wait([
        auth.freshAccessToken(rejected: 'old'),
        dio.get<dynamic>('/wallet'),
      ]);
      expect(results.first, 'new');
      expect(
        adapter.calls.where((c) => c.path == '/auth/refresh'),
        hasLength(1),
      );
    });

    test('refresh fails on the network → null, session kept', () async {
      setUpDio({'/auth/refresh': (_) => (500, null)});
      expect(await auth.freshAccessToken(rejected: 'old'), isNull);
      expect(expired, 0);
    });
  });
}
