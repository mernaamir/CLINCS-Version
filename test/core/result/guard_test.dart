import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';

void main() {
  test('a value comes back as Ok', () async {
    expect(await guard(() async => 42), const Ok(42));
  });

  test('no answer becomes NetworkFailure', () async {
    final result = await guard<int>(() => throw const NetworkException());
    expect(result, const Err<int>(NetworkFailure()));
  });

  test('API statuses map to their failures', () async {
    Future<Failure> failureFor(int status) async {
      final result = await guard<int>(
        () => throw ApiException(statusCode: status, code: 'c'),
      );
      return (result as Err<int>).failure;
    }

    expect(await failureFor(401), isA<UnauthorizedFailure>());
    expect(await failureFor(404), isA<NotFoundFailure>());
    expect(await failureFor(409), isA<ConflictFailure>());
    expect(await failureFor(422), isA<ValidationFailure>());
    expect(await failureFor(500), isA<ServerFailure>());
  });

  test('anything else becomes UnknownFailure', () async {
    final result = await guard<int>(() => throw StateError('bug'));
    expect(result, const Err<int>(UnknownFailure()));
  });
}
