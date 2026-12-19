import 'package:dio/dio.dart';

/// Every date in the API's queries is `format: date` (`YYYY-MM-DD`), but the
/// generated client passes a [DateTime] and dio would send it with the time —
/// 400 `validation_failed`. The calendar day is taken as is, without a zone.
class DateQueryInterceptor extends Interceptor {
  const DateQueryInterceptor();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.queryParameters = options.queryParameters.map(
      (key, value) => MapEntry(
        key,
        value is DateTime ? value.toIso8601String().substring(0, 10) : value,
      ),
    );
    handler.next(options);
  }
}
