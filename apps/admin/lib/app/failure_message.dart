import 'package:zeus_admin/l10n/app_localizations.dart';
import 'package:zeus_core/zeus_core.dart';

/// User-facing text for an [AppFailure] (codes: docs/specs/auth.md).
extension FailureMessage on AppFailure {
  String message(AppLocalizations l) => switch (this) {
    NetworkFailure() => l.errorNetwork,
    OtpInvalidFailure() => l.errorOtpInvalid,
    OtpExpiredFailure() => l.errorOtpExpired,
    OtpLockedFailure(:final retryAfter) => l.errorOtpLocked(
      (retryAfter.inSeconds / 60).ceil(),
    ),
    RateLimitedFailure(:final retryAfter) => l.errorRateLimited(
      retryAfter.inSeconds,
    ),
    // `role_mismatch`: the number has no admin role.
    ForbiddenFailure() => l.errorNotAdmin,
    StationOfflineFailure() => l.errorStationOffline,
    MonthClosedFailure() => l.errorMonthClosed,
    MonthNotOverFailure() => l.closeBlockRunning,
    PayoutExceedsOwedFailure() => l.errorPayoutExceedsOwed,
    PayoutDuplicateFailure() => l.errorPayoutDuplicate,
    RefundExceedsCostFailure() => l.errorRefundExceedsCost,
    SessionNotRefundableFailure() => l.errorSessionNotRefundable,
    UserExistsFailure() => l.errorUserExists,
    BalanceNotZeroFailure() => l.errorBalanceNotZero,
    PartnerHasHistoryFailure() => l.errorPartnerHasHistory,
    CannotChangeSelfFailure() => l.errorCannotChangeSelf,
    UnsupportedDocumentFailure() => l.errorUnsupportedDocument,
    StationExistsFailure() => l.errorStationExists,
    ConnectorInUseFailure() => l.errorConnectorInUse,
    UnsupportedPhotoFailure() => l.errorUnsupportedPhoto,
    PayloadTooLargeFailure() => l.errorPayloadTooLarge,
    StorageUnavailableFailure() => l.errorStorageUnavailable,
    _ => l.errorUnknown,
  };
}
