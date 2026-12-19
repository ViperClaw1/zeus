import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';

void main() {
  test('dates go as YYYY-MM-DD, the rest as is', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://x'))
      ..interceptors.addAll([
        const DateQueryInterceptor(),
        InterceptorsWrapper(
          onRequest: (o, h) => h.resolve(Response(requestOptions: o)),
        ),
      ]);
    final res = await dio.get<void>(
      '/admin/stats',
      queryParameters: {'period': 'day', 'date': DateTime(2026, 12, 9, 23)},
    );
    expect(res.requestOptions.uri.query, 'period=day&date=2026-12-09');
  });

  test('Almaty wall time does not depend on the device zone', () {
    final t = almatyTime(DateTime.utc(2026, 12, 31, 19));
    expect((t.year, t.month, t.day, t.hour), (2027, 1, 1, 0));
  });
}
