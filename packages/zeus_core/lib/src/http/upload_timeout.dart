import 'package:dio/dio.dart';

/// File uploads (10 MB at most) get two minutes: in the browser the receive
/// timeout covers the whole request, sending included, so the usual one would
/// cut a slow upload. The generated client has no per-call timeout.
class UploadTimeout extends Interceptor {
  const UploadTimeout();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.data is FormData) {
      options.receiveTimeout = const Duration(minutes: 2);
    }
    handler.next(options);
  }
}
