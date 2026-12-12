import 'package:zeus_core/zeus_core.dart';
import 'package:zeus_mobile/l10n/app_localizations.dart';

/// User-facing text for an [AppFailure] (codes: docs/specs/auth.md).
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
    PartnerNotFoundFailure() => l10n.errorPartnerNotFound,
    ForbiddenFailure() => l10n.errorForbidden,
    NotFoundFailure() => l10n.errorNotFound,
    UnauthorizedFailure() || UnknownFailure() => l10n.errorUnknown,
  };
}
