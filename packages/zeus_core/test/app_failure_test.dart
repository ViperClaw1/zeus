import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zeus_core/zeus_core.dart';

DioException http(int status, {String? code, String? retryAfter}) {
  final options = RequestOptions(path: '/auth/verify');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {
        'type': 'about:blank',
        'title': 't',
        'status': status,
        'code': ?code,
      },
      headers: Headers.fromMap({
        if (retryAfter != null) 'retry-after': [retryAfter],
      }),
    ),
  );
}

void main() {
  test('maps Problem.code from docs/specs/auth.md', () {
    expect(
      AppFailure.from(http(401, code: 'otp_invalid')),
      isA<OtpInvalidFailure>(),
    );
    expect(
      AppFailure.from(http(401, code: 'otp_expired')),
      isA<OtpExpiredFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'balance_not_zero')),
      isA<BalanceNotZeroFailure>(),
    );
    expect(
      AppFailure.from(http(403, code: 'role_mismatch')),
      isA<ForbiddenFailure>(),
    );
    expect(AppFailure.from(http(404)), isA<NotFoundFailure>());
    expect(
      AppFailure.from(http(402, code: 'insufficient_funds')),
      isA<InsufficientFundsFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'session_active')),
      isA<SessionActiveFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'connector_busy')),
      isA<ConnectorBusyFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'connector_unavailable')),
      isA<ConnectorUnavailableFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'station_offline')),
      isA<StationOfflineFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'station_disabled')),
      isA<StationOfflineFailure>(),
    );
    expect(
      AppFailure.from(http(400, code: 'validation_failed')),
      isA<ValidationFailure>(),
    );
    expect(
      AppFailure.from(http(400, code: 'unsupported_document')),
      isA<UnsupportedDocumentFailure>(),
    );
    expect(AppFailure.from(http(413)), isA<PayloadTooLargeFailure>());
    expect(
      AppFailure.from(http(409, code: 'station_exists')),
      isA<StationExistsFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'connector_in_use')),
      isA<ConnectorInUseFailure>(),
    );
    expect(
      AppFailure.from(http(400, code: 'unsupported_photo')),
      isA<UnsupportedPhotoFailure>(),
    );
    expect(
      AppFailure.from(http(503, code: 'storage_unavailable')),
      isA<StorageUnavailableFailure>(),
    );
    expect(
      AppFailure.from(http(503, code: 'payments_unavailable')),
      isA<PaymentsUnavailableFailure>(),
    );
    expect(
      AppFailure.from(http(404, code: 'card_not_found')),
      isA<CardNotFoundFailure>(),
    );
    expect(
      AppFailure.from(http(400, code: 'amount_out_of_range')),
      isA<ValidationFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'month_closed')),
      isA<MonthClosedFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'month_not_over')),
      isA<MonthNotOverFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'payout_exceeds_owed')),
      isA<PayoutExceedsOwedFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'refund_exceeds_cost')),
      isA<RefundExceedsCostFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'session_not_refundable')),
      isA<SessionNotRefundableFailure>(),
    );
    expect(
      AppFailure.from(http(409, code: 'payout_duplicate')),
      isA<PayoutDuplicateFailure>(),
    );
    expect(
      AppFailure.from(http(404, code: 'not_found')),
      isA<NotFoundFailure>(),
    );
  });

  test('429 carries Retry-After', () {
    final locked = AppFailure.from(
      http(429, code: 'otp_locked', retryAfter: '840'),
    );
    expect(
      (locked as OtpLockedFailure).retryAfter,
      const Duration(seconds: 840),
    );

    final early = AppFailure.from(
      http(429, code: 'otp_resend_too_early', retryAfter: '42'),
    );
    expect(
      (early as RateLimitedFailure).retryAfter,
      const Duration(seconds: 42),
    );
  });

  test('no response → network failure; other errors → unknown', () {
    final noResponse = DioException.connectionError(
      requestOptions: RequestOptions(),
      reason: 'offline',
    );
    expect(AppFailure.from(noResponse), isA<NetworkFailure>());
    expect(AppFailure.from(StateError('x')), isA<UnknownFailure>());
    expect(AppFailure.from(http(500)), isA<UnknownFailure>());
  });

  test('a file request gets its Problem as bytes', () {
    AppFailure file(List<int> body) {
      final options = RequestOptions(path: '/partner/documents/1');
      return AppFailure.from(
        DioException.badResponse(
          statusCode: 503,
          requestOptions: options,
          response: Response(
            requestOptions: options,
            statusCode: 503,
            data: body,
          ),
        ),
      );
    }

    expect(
      file(utf8.encode('{"code":"storage_unavailable"}')),
      isA<StorageUnavailableFailure>(),
    );
    expect(file(utf8.encode('<html>')), isA<UnknownFailure>());
  });
}
