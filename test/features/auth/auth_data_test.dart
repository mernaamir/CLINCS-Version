import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/auth/data/datasources/fake_auth_data_source.dart';
import 'package:urclinic_clinic_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/domain/services/auth_validators.dart';

import '../../helpers/auth_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthRepositoryImpl repository;
  setUp(
    () => repository = AuthRepositoryImpl(
      FakeAuthDataSource(bundle: AuthTestAssetBundle(), latency: Duration.zero),
    ),
  );

  group('sign in (mock accounts)', () {
    test(
      'the approved clinic signs in, email case and spaces ignored',
      () async {
        final result = await repository.signIn(
          email: '  Info@AlnoorDental.com.kw ',
          password: 'Alnoor@2026',
        );
        expect(
          result,
          isA<Ok<ClinicAccount>>().having(
            (r) => r.value.status,
            'status',
            AccountStatus.approved,
          ),
        );
      },
    );

    test('a pending clinic signs in as pending (R60)', () async {
      final result = await repository.signIn(
        email: 'reception@alshifa-clinic.com.kw',
        password: 'Shifa@2026',
      );
      expect((result as Ok<ClinicAccount>).value.isApproved, isFalse);
    });

    test('a wrong password is an UnauthorizedFailure', () async {
      final result = await repository.signIn(
        email: 'info@alnoordental.com.kw',
        password: 'wrong',
      );
      expect(
        result,
        isA<Err<ClinicAccount>>().having(
          (r) => r.failure,
          'failure',
          isA<UnauthorizedFailure>(),
        ),
      );
    });
  });

  group('register', () {
    test(
      'a new clinic waits for approval, then can sign in as pending',
      () async {
        final sent = await repository.register(
          clinicName: ' مركز الريان الطبي ',
          email: 'info@alrayyan.com.kw',
          password: 'Rayyan@2026',
        );
        final account = (sent as Ok<ClinicAccount>).value;
        expect(account.clinicName, 'مركز الريان الطبي');
        expect(account.status, AccountStatus.pending);

        final signIn = await repository.signIn(
          email: 'info@alrayyan.com.kw',
          password: 'Rayyan@2026',
        );
        expect((signIn as Ok<ClinicAccount>).value.isApproved, isFalse);
      },
    );

    test('an email already registered is a ConflictFailure', () async {
      final result = await repository.register(
        clinicName: 'عيادة',
        email: 'info@alnoordental.com.kw',
        password: 'x',
      );
      expect((result as Err).failure, isA<ConflictFailure>());
    });
  });

  test('a reset link "sends" for any email, revealing nothing', () async {
    expect(
      await repository.sendResetLink('nobody@nowhere.com'),
      isA<Ok<void>>(),
    );
  });

  test('validators follow the canvas', () {
    expect(AuthValidators.isBlank('   '), isTrue);
    expect(AuthValidators.isEmail('name@example.com'), isTrue);
    for (final bad in ['name', 'name@', 'name@example', 'a b@c.d']) {
      expect(AuthValidators.isEmail(bad), isFalse, reason: bad);
    }
  });
}
