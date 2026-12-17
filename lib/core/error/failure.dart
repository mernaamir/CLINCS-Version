import 'package:equatable/equatable.dart';

/// Typed failure returned by repositories inside `Err`.
///
/// Only the failures the knowledge base describes exist (plan §8: offline,
/// server error, session ended, a time booked from another device, invalid
/// fields). More are added when the API contract names them.
///
/// Presentation turns it into text with `FailureL10n` (core/l10n), so this
/// layer stays free of localization.
sealed class Failure extends Equatable {
  const Failure({this.code, this.serverMessage});

  /// Stable machine code for business errors, when the backend sends one.
  final String? code;

  /// Backend message as received. Never shown to users.
  final String? serverMessage;

  @override
  List<Object?> get props => [code, serverMessage];
}

/// No response: offline, DNS, timeout, TLS.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

/// The session ended; the app returns to sign-in with a reason.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.code, super.serverMessage});
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.code, super.serverMessage});
}

/// The data changed elsewhere first, such as a time booked from another
/// device (R69). What the user typed must survive it.
final class ConflictFailure extends Failure {
  const ConflictFailure({super.code, super.serverMessage});

  bool get isSlotTaken => code == 'slot_taken' || serverMessage == 'slot_taken';
}

final class ValidationFailure extends Failure {
  const ValidationFailure({
    this.fieldCodes = const {},
    super.code,
    super.serverMessage,
  });

  /// Field name (camelCase) → stable codes: forms show their own text by
  /// code.
  final Map<String, List<String>> fieldCodes;

  String? firstCodeFor(String field) => fieldCodes[field]?.firstOrNull;

  @override
  List<Object?> get props => [...super.props, fieldCodes];
}

final class ServerFailure extends Failure {
  const ServerFailure({this.statusCode, super.code, super.serverMessage});

  final int? statusCode;

  @override
  List<Object?> get props => [...super.props, statusCode];
}

/// Anything unexpected (parsing, programming errors). Always logged with
/// its stack.
final class UnknownFailure extends Failure {
  const UnknownFailure();
}
