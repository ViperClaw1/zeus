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

    final data = response.data;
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
      (_, 'validation_failed') => const ValidationFailure(),
      (429, _) => RateLimitedFailure(Duration(seconds: retryAfter ?? 60)),
      (401, _) => const UnauthorizedFailure(),
      (403, _) => const ForbiddenFailure(),
      (404, _) => const NotFoundFailure(),
      _ => UnknownFailure(error),
    };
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

/// 409 on `DELETE /me`: money on the wallet — only support can close it.
final class BalanceNotZeroFailure extends AppFailure {
  const BalanceNotZeroFailure();
}

/// 402: wallet below 100 ₸ or below the hold (spec charging-session).
final class InsufficientFundsFailure extends AppFailure {
  const InsufficientFundsFailure();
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

/// 409: a payout with this payment order number is already recorded.
final class PayoutDuplicateFailure extends AppFailure {
  const PayoutDuplicateFailure();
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
