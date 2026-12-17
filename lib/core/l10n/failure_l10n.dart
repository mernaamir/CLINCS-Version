import 'package:easy_localization/easy_localization.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';

/// A failed state may be reached with no failure named. It still has to say
/// something; forcing the failure there would stop the whole screen.
extension MaybeFailureL10n on Failure? {
  String get messageOrUnknown =>
      (this ?? const UnknownFailure()).localizedMessage;
}

/// User-facing text for a [Failure]. Raw backend text never reaches the
/// screen. The texts come from the canvas panels "ما في اتصال",
/// "خطأ من الخادم", "انتهت الجلسة" and "الوقت انحجز من جهاز ثاني".
extension FailureL10n on Failure {
  // ASSUMPTION(design): not-found, validation and unexpected failures have no
  // drawn text, so they reuse the server-error text (STATUS D-004).
  String get localizedMessage => switch (this) {
    NetworkFailure() => 'error_network'.tr(),
    UnauthorizedFailure() => 'error_session_ended'.tr(),
    ConflictFailure(code: 'booked_time') ||
    ConflictFailure(
      serverMessage: 'booked_time',
    ) => 'error_week_booked_time'.tr(),
    ConflictFailure() => 'error_conflict'.tr(),
    ServerFailure(statusCode: 403) => 'error_forbidden'.tr(),
    ServerFailure(statusCode: 429) => 'error_rate_limit'.tr(),
    ValidationFailure(serverMessage: 'email_taken') => 'error_email_taken'.tr(),
    ServerFailure() ||
    NotFoundFailure() ||
    ValidationFailure() ||
    UnknownFailure() => 'error_server'.tr(),
  };
}
