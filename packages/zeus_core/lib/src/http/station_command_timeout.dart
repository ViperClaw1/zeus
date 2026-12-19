import 'package:dio/dio.dart';

/// Station commands (Reset, UnlockConnector) are answered only after the
/// station answers, up to 40 s (spec admin-panel): the usual receive timeout
/// would report a network error while the command still runs. The generated
/// client has no per-call timeout, hence by path.
class StationCommandTimeout extends Interceptor {
  const StationCommandTimeout();

  static final _command = RegExp(r'/(reset|unlock)$');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_command.hasMatch(options.path)) {
      options.receiveTimeout = const Duration(seconds: 45);
    }
    handler.next(options);
  }
}
