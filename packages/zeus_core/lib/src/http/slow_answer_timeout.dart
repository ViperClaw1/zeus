import 'package:dio/dio.dart';

/// Station commands (Reset, UnlockConnector) are answered only after the
/// station answers, up to 40 s (spec admin-panel), and the partner's Excel
/// report is built while the request waits (ADR-0016): the usual receive
/// timeout would report a network error while the server still works. The
/// generated client has no per-call timeout, hence by path.
class SlowAnswerTimeout extends Interceptor {
  const SlowAnswerTimeout();

  static final _slow = RegExp(r'/(reset|unlock|reports\.xlsx)$');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_slow.hasMatch(options.path)) {
      options.receiveTimeout = const Duration(seconds: 45);
    }
    handler.next(options);
  }
}
