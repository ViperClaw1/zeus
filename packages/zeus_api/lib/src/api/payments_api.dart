//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

// ignore: unused_import
import 'dart:convert';
import 'package:zeus_api/src/deserialize.dart';
import 'package:dio/dio.dart';

import 'package:zeus_api/src/model/problem.dart';

class PaymentsApi {

  final Dio _dio;

  const PaymentsApi(this._dio);

  /// Тестовый чек (dev/staging)
  /// Страница, на которую ведёт &#x60;receiptUrl&#x60; при тестовом фискальном провайдере (&#x60;FISCAL_PROVIDER&#x3D;fake&#x60;, ADR-0019): станция, дата, энергия, тариф, сумма и пометка «не фискальный документ». Без авторизации, как страница ОФД; персональных данных нет. С настоящим провайдером — 404, &#x60;receiptUrl&#x60; ведёт на страницу ОФД. 
  ///
  /// Parameters:
  /// * [sessionId] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [String] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<String>> getTestReceipt({ 
    required String sessionId,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/test-receipts/{sessionId}'.replaceAll('{' r'sessionId' '}', Uri.encodeComponent(sessionId.toString()),);
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    String? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<String, String>(rawData, 'String', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<String>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Протокол поставщика Kaspi (check / pay)
  /// Вызывает Kaspi.kz, не приложение. Протокол — «Протокол взаимодействия АО «KaspiBank» с Компаниями поставщиками услуг». Ответ всегда HTTP 200 с кодом &#x60;result&#x60;: 0 — счёт найден / платёж зачислен, 1 — абонент не найден, 5 — другая ошибка (сумма вне 100–200 000 ₸, неверные параметры). Повтор &#x60;pay&#x60; с тем же &#x60;txn_id&#x60; — ответ первого &#x60;pay&#x60;. Дополнительные параметры &#x60;data1…dataN&#x60; допускаются и не читаются. Сбой сервера — 5xx: для Kaspi это «нет ответа». 
  ///
  /// Parameters:
  /// * [command] 
  /// * [txnId] - Номер запроса в Kaspi, до 18 цифр
  /// * [account] - Телефон клиента без «+» (регулярное выражение, которое даём Kaspi)
  /// * [sum] - Тенге с точкой, «500.00»; в `check` — заглушка, не проверяется
  /// * [txnDate] - Только `pay` — дата учёта платежа в Kaspi, ГГГГММДДЧЧММСС
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [String] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<String>> kaspiProviderProtocol({ 
    required String command,
    required String txnId,
    required String account,
    String? sum,
    String? txnDate,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/payments/kaspi';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'apiKey',
            'name': 'kaspiIpAllowlist',
            'keyName': 'X-Forwarded-For',
            'where': 'header',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      r'command': command,
      r'txn_id': txnId,
      r'account': account,
      if (sum != null) r'sum': sum,
      if (txnDate != null) r'txn_date': txnDate,
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    String? _responseData;

    try {
final rawData = _response.data;
_responseData = rawData == null ? null : deserialize<String, String>(rawData, 'String', growable: true);

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<String>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
