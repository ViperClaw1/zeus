import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';

void main() {
  Future<Duration?> timeoutOf(String path) async {
    final dio = Dio(BaseOptions(receiveTimeout: const Duration(seconds: 15)))
      ..interceptors.addAll([
        const SlowAnswerTimeout(),
        InterceptorsWrapper(
          onRequest: (o, h) => h.resolve(Response(requestOptions: o)),
        ),
      ]);
    return (await dio.post<void>(path)).requestOptions.receiveTimeout;
  }

  test('commands and the report get 45 s, the rest keep 15 s', () async {
    const s = '/admin/stations/s1';
    expect(await timeoutOf('$s/reset'), const Duration(seconds: 45));
    expect(
      await timeoutOf('$s/connectors/c1/unlock'),
      const Duration(seconds: 45),
    );
    expect(
      await timeoutOf('/partner/reports.xlsx'),
      const Duration(seconds: 45),
    );
    expect(await timeoutOf('$s/photos'), const Duration(seconds: 15));
  });
}
