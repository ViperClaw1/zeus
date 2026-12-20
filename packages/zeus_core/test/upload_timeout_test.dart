import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';

void main() {
  test('only a file upload waits longer', () async {
    final dio = Dio(BaseOptions(receiveTimeout: const Duration(seconds: 15)))
      ..interceptors.addAll([
        const UploadTimeout(),
        InterceptorsWrapper(
          onRequest: (o, h) => h.resolve(Response(requestOptions: o)),
        ),
      ]);
    Future<Duration?> timeoutOf(Object data) async =>
        (await dio.post<void>('/x', data: data)).requestOptions.receiveTimeout;
    expect(await timeoutOf(FormData()), const Duration(minutes: 2));
    expect(await timeoutOf({'a': 1}), const Duration(seconds: 15));
  });
}
