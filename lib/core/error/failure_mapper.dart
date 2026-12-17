import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/logging/app_logger.dart';

/// Maps any thrown error to a [Failure], exactly once (called by `guard`).
///
/// Expected API/network errors are logged as info; anything else is logged
/// as an error with its stack trace.
abstract final class FailureMapper {
  static Failure fromError(Object error, [StackTrace? stackTrace]) {
    switch (error) {
      case NetworkException():
        AppLogger.info('Network unavailable: ${error.reason}');
        return const NetworkFailure();
      case ApiException():
        AppLogger.info('API ${error.statusCode} code=${error.code}');
        return fromApiException(error);
      default:
        AppLogger.error(error, stackTrace, 'Unexpected error');
        return const UnknownFailure();
    }
  }

  // ASSUMPTION(api): the status codes below follow common HTTP use; the
  // backend contract does not exist yet (STATUS D-001).
  static Failure fromApiException(ApiException e) => switch (e.statusCode) {
    400 || 422 => ValidationFailure(
      fieldCodes: e.fieldCodes,
      code: e.code,
      serverMessage: e.message,
    ),
    401 => UnauthorizedFailure(code: e.code, serverMessage: e.message),
    404 => NotFoundFailure(code: e.code, serverMessage: e.message),
    409 => ConflictFailure(code: e.code, serverMessage: e.message),
    _ => ServerFailure(
      statusCode: e.statusCode,
      code: e.code,
      serverMessage: e.message,
    ),
  };
}
