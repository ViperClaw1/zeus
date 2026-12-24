import 'dart:convert';

import 'package:dio/dio.dart';

/// Every error the UI can show. Built from RFC 9457 `Problem.code`
/// (codes: docs/specs/auth.md) or from transport errors.
sealed class AppFailure implements Exception {
  const AppFailure();

  factory AppFailure.from(Object error) {
    if (error is AppFailure) return error;
    if (error is! DioException) return UnknownFailure(error);
    final response = error.response;
    if (response == null) return const NetworkFailure();

    final data = _problem(response.data);
    final code = data is Map<String, dynamic> ? data['code'] as String? : null;
    final retryAfter = int.tryParse(
      response.headers.value('retry-after') ?? '',
    );

    return switch ((response.statusCode, code)) {
      (_, 'otp_invalid') => const OtpInvalidFailure(),
      (_, 'otp_expired') => const OtpExpiredFailure(),
      (_, 'otp_locked') => OtpLockedFailure(
        Duration(seconds: retryAfter ?? 900),
      ),
      (_, 'role_mismatch') => const ForbiddenFailure(),
      (_, 'insufficient_funds') => const InsufficientFundsFailure(),
      (_, 'balance_not_zero') => const BalanceNotZeroFailure(),
      (_, 'session_active') => const SessionActiveFailure(),
      (_, 'connector_busy') => const ConnectorBusyFailure(),
      (_, 'connector_unavailable') => const ConnectorUnavailableFailure(),
      // Disabled in the admin: the client shows one «Недоступна» for both
      // (docs/design.md, questions 10–11).
      (_, 'station_offline' || 'station_disabled') =>
        const StationOfflineFailure(),
      (_, 'month_closed') => const MonthClosedFailure(),
      (_, 'month_not_over') => const MonthNotOverFailure(),
      (_, 'payout_exceeds_owed') => const PayoutExceedsOwedFailure(),
      (_, 'payout_duplicate') => const PayoutDuplicateFailure(),
      (_, 'refund_exceeds_cost') => const RefundExceedsCostFailure(),
      (_, 'session_not_refundable') => const SessionNotRefundableFailure(),
      (_, 'user_exists') => const UserExistsFailure(),
      (_, 'partner_has_history') => const PartnerHasHistoryFailure(),
      (_, 'cannot_change_self') => const CannotChangeSelfFailure(),
      (_, 'unsupported_document') => const UnsupportedDocumentFailure(),
      (_, 'station_exists') => const StationExistsFailure(),
      (_, 'connector_in_use') => const ConnectorInUseFailure(),
      (_, 'unsupported_photo') => const UnsupportedPhotoFailure(),
      (_, 'storage_unavailable') => const StorageUnavailableFailure(),
      (_, 'payments_unavailable') => const PaymentsUnavailableFailure(),
      (_, 'card_not_found') => const CardNotFoundFailure(),
      // The app checks the range first; the server's is the same.
      (_, 'amount_out_of_range') => const ValidationFailure(),
      // The proxy answers without a code.
      (413, _) => const PayloadTooLargeFailure(),
      (_, 'validation_failed') => const ValidationFailure(),
      (429, _) => RateLimitedFailure(Duration(seconds: retryAfter ?? 60)),
      (401, _) => const UnauthorizedFailure(),
      (403, _) => const ForbiddenFailure(),
      (404, _) => const NotFoundFailure(),
      _ => UnknownFailure(error),
    };
  }
}

/// A file download (`ResponseType.bytes`) gets its `Problem` as bytes too.
Object? _problem(Object? data) {
  if (data is! List<int>) return data;
  try {
    return jsonDecode(utf8.decode(data));
  } on FormatException {
    return null;
  }
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure();
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure();
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure();
}

/// `otp_resend_too_early`, `otp_hourly_limit` or any other 429.
final class RateLimitedFailure extends AppFailure {
  const RateLimitedFailure(this.retryAfter);
  final Duration retryAfter;
}

final class OtpInvalidFailure extends AppFailure {
  const OtpInvalidFailure();
}

final class OtpExpiredFailure extends AppFailure {
  const OtpExpiredFailure();
}

final class OtpLockedFailure extends AppFailure {
  const OtpLockedFailure(this.retryAfter);
  final Duration retryAfter;
}

/// 409: money on the account — a client needs support to close it, the admin
/// can't delete it.
final class BalanceNotZeroFailure extends AppFailure {
  const BalanceNotZeroFailure();
}

/// 402: 100 ₸ or less on the wallet (spec charging-session).
final class InsufficientFundsFailure extends AppFailure {
  const InsufficientFundsFailure();
}

/// 409: the client is already charging — one wallet, one session.
final class SessionActiveFailure extends AppFailure {
  const SessionActiveFailure();
}

/// 409: another session already runs on the connector.
final class ConnectorBusyFailure extends AppFailure {
  const ConnectorBusyFailure();
}

/// 409: the connector is charging, faulted or unavailable.
final class ConnectorUnavailableFailure extends AppFailure {
  const ConnectorUnavailableFailure();
}

/// 409: the station is not connected (`station_offline`) or is disabled in
/// the admin (`station_disabled`).
final class StationOfflineFailure extends AppFailure {
  const StationOfflineFailure();
}

/// 409: the station's month is closed, its opex can't change any more.
final class MonthClosedFailure extends AppFailure {
  const MonthClosedFailure();
}

/// 409: the month is still running (Almaty), it can't be closed yet.
final class MonthNotOverFailure extends AppFailure {
  const MonthNotOverFailure();
}

/// 409: the payout is larger than the debt to the partner.
final class PayoutExceedsOwedFailure extends AppFailure {
  const PayoutExceedsOwedFailure();
}

/// 409: the refund is larger than what is left of the session's cost.
final class RefundExceedsCostFailure extends AppFailure {
  const RefundExceedsCostFailure();
}

/// 409: the session is not paid (yet) or its account is deleted.
final class SessionNotRefundableFailure extends AppFailure {
  const SessionNotRefundableFailure();
}

/// 409: a payout with this payment order number is already recorded.
final class PayoutDuplicateFailure extends AppFailure {
  const PayoutDuplicateFailure();
}

/// 409: the phone already has an account with this role.
final class UserExistsFailure extends AppFailure {
  const UserExistsFailure();
}

/// 409: a partner with stations, accruals or payouts can't be deleted.
final class PartnerHasHistoryFailure extends AppFailure {
  const PartnerHasHistoryFailure();
}

/// 409: an admin can't block or delete their own account.
final class CannotChangeSelfFailure extends AppFailure {
  const CannotChangeSelfFailure();
}

/// 400: the uploaded file is not a PDF.
final class UnsupportedDocumentFailure extends AppFailure {
  const UnsupportedDocumentFailure();
}

/// 409: the station number or its OCPP id is taken.
final class StationExistsFailure extends AppFailure {
  const StationExistsFailure();
}

/// 409: a connector with charges in the history can't be removed.
final class ConnectorInUseFailure extends AppFailure {
  const ConnectorInUseFailure();
}

/// 400: the uploaded file is not a JPEG, PNG or WebP.
final class UnsupportedPhotoFailure extends AppFailure {
  const UnsupportedPhotoFailure();
}

/// 413: the uploaded file is over the limit.
final class PayloadTooLargeFailure extends AppFailure {
  const PayloadTooLargeFailure();
}

/// 503: the server has no file storage configured.
final class StorageUnavailableFailure extends AppFailure {
  const StorageUnavailableFailure();
}

/// 503 `payments_unavailable`: no acquirer on this server, card top-ups are off
/// (ADR-0018).
final class PaymentsUnavailableFailure extends AppFailure {
  const PaymentsUnavailableFailure();
}

/// 404 `card_not_found`: the saved card was deleted (another device).
final class CardNotFoundFailure extends AppFailure {
  const CardNotFoundFailure();
}

/// 400 `validation_failed`: the app sent what the API rejects.
final class ValidationFailure extends AppFailure {
  const ValidationFailure();
}

/// Any other 404: the resource is gone (a station removed by the admin).
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure();
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure(this.cause);
  final Object cause;
}
