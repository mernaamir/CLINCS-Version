/// What a data source throws. `guard` turns it into a `Failure` once.
///
/// Fake data sources (mock mode) throw these to play the error states
/// drawn in the canvas; the remote data sources will throw them too once
/// the API contract exists.
sealed class AppException implements Exception {
  const AppException();
}

/// The request never got an answer.
final class NetworkException extends AppException {
  const NetworkException([this.reason = '']);

  final String reason;

  @override
  String toString() => 'NetworkException($reason)';
}

/// The server answered with an error.
final class ApiException extends AppException {
  const ApiException({
    required this.statusCode,
    this.code,
    this.message,
    this.fieldCodes = const {},
  });

  final int statusCode;
  final String? code;
  final String? message;
  final Map<String, List<String>> fieldCodes;

  @override
  String toString() => 'ApiException($statusCode, code=$code)';
}
