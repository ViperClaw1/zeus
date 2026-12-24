import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

/// User-facing text for an [AppFailure] (codes: docs/specs/auth.md,
/// charging-session.md).
extension FailureMessage on AppFailure {
  String message(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.errorNetwork,
    OtpInvalidFailure() => l10n.errorOtpInvalid,
    OtpExpiredFailure() => l10n.errorOtpExpired,
    OtpLockedFailure(:final retryAfter) => l10n.errorOtpLocked(
      (retryAfter.inSeconds / 60).ceil(),
    ),
    RateLimitedFailure(:final retryAfter) => l10n.errorRateLimited(
      retryAfter.inSeconds,
    ),
    ForbiddenFailure() => l10n.errorForbidden,
    NotFoundFailure() => l10n.errorNotFound,
    InsufficientFundsFailure() => l10n.errorInsufficientFunds,
    SessionActiveFailure() => l10n.errorSessionActive,
    ConnectorBusyFailure() => l10n.errorConnectorBusy,
    ConnectorUnavailableFailure() => l10n.errorConnectorUnavailable,
    StationOfflineFailure() => l10n.errorStationOffline,
    ValidationFailure() => l10n.errorValidation,
    BalanceNotZeroFailure() => l10n.errorBalanceNotZero,
    StorageUnavailableFailure() => l10n.errorStorageUnavailable,
    PaymentsUnavailableFailure() => l10n.errorPaymentsUnavailable,
    CardNotFoundFailure() => l10n.errorCardNotFound,
    // Months, payouts, accounts and uploads are the admin's.
    UnsupportedDocumentFailure() ||
    StationExistsFailure() ||
    ConnectorInUseFailure() ||
    UnsupportedPhotoFailure() ||
    PayloadTooLargeFailure() ||
    UserExistsFailure() ||
    PartnerHasHistoryFailure() ||
    CannotChangeSelfFailure() ||
    MonthClosedFailure() ||
    PayoutExceedsOwedFailure() ||
    PayoutDuplicateFailure() ||
    RefundExceedsCostFailure() ||
    SessionNotRefundableFailure() ||
    MonthNotOverFailure() ||
    UnauthorizedFailure() ||
    UnknownFailure() => l10n.errorUnknown,
  };
}
