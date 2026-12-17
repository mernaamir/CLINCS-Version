import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/cubit/register_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';

import '../../helpers/auth_fakes.dart';

void main() {
  late MockAuthRepository repository;
  setUp(() => repository = MockAuthRepository());

  group('SignInCubit', () {
    blocTest<SignInCubit, SignInState>(
      'empty fields show their errors and send nothing (LoginErrors)',
      build: () => SignInCubit(repository),
      act: (c) => c.submit(email: '  ', password: ''),
      expect: () => [
        const SignInState(emailMissing: true, passwordMissing: true),
      ],
      verify: (_) => verifyNever(
        () => repository.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ),
    );

    blocTest<SignInCubit, SignInState>(
      'editing a field clears its error only',
      build: () => SignInCubit(repository),
      seed: () => const SignInState(emailMissing: true, passwordMissing: true),
      act: (c) => c.emailEdited(),
      expect: () => [const SignInState(passwordMissing: true)],
    );

    blocTest<SignInCubit, SignInState>(
      'wrong credentials keep the failure for the banner (LoginFailed)',
      build: () {
        when(
          () => repository.signIn(email: 'a@b.co', password: 'x'),
        ).thenAnswer((_) async => const Err(UnauthorizedFailure()));
        return SignInCubit(repository);
      },
      act: (c) => c.submit(email: 'a@b.co', password: 'x'),
      expect: () => [
        const SignInState(status: LoadStatus.loading),
        const SignInState(
          status: LoadStatus.failure,
          failure: UnauthorizedFailure(),
        ),
      ],
      verify: (c) => expect(c.state.wrongCredentials, isTrue),
    );

    blocTest<SignInCubit, SignInState>(
      'success carries the account',
      build: () {
        when(
          () => repository.signIn(email: 'a@b.co', password: 'x'),
        ).thenAnswer((_) async => const Ok(approvedAccount));
        return SignInCubit(repository);
      },
      act: (c) => c.submit(email: 'a@b.co', password: 'x'),
      skip: 1,
      expect: () => [const SignInState(account: approvedAccount)],
    );
  });

  group('RegisterCubit', () {
    blocTest<RegisterCubit, RegisterState>(
      'checks name, email shape and password on send',
      build: () => RegisterCubit(repository),
      act: (c) => c.submit(clinicName: '', email: 'name@', password: ''),
      expect: () => [
        const RegisterState(
          nameMissing: true,
          emailProblem: EmailProblem.invalid,
          passwordMissing: true,
        ),
      ],
    );

    blocTest<RegisterCubit, RegisterState>(
      'a missing email says so, not "invalid"',
      build: () => RegisterCubit(repository),
      act: (c) => c.submit(clinicName: 'x', email: ' ', password: 'x'),
      expect: () => [const RegisterState(emailProblem: EmailProblem.missing)],
    );

    blocTest<RegisterCubit, RegisterState>(
      'sending returns the pending account',
      build: () {
        when(
          () => repository.register(
            clinicName: 'مجمع الشفاء الطبي',
            email: 'a@b.co',
            password: 'x',
          ),
        ).thenAnswer((_) async => const Ok(pendingAccount));
        return RegisterCubit(repository);
      },
      act: (c) => c.submit(
        clinicName: 'مجمع الشفاء الطبي',
        email: 'a@b.co',
        password: 'x',
      ),
      skip: 1,
      expect: () => [const RegisterState(account: pendingAccount)],
    );
  });

  group('ForgotPasswordCubit', () {
    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      'an empty email shows its error',
      build: () => ForgotPasswordCubit(repository),
      act: (c) => c.send(''),
      expect: () => [const ForgotPasswordState(emailMissing: true)],
    );

    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      'the first send shows "sent"; sending again counts for the toast',
      build: () {
        when(
          () => repository.sendResetLink('a@b.co'),
        ).thenAnswer((_) async => const Ok(null));
        return ForgotPasswordCubit(repository);
      },
      act: (c) async {
        await c.send('a@b.co');
        await c.send('a@b.co');
      },
      expect: () => [
        const ForgotPasswordState(status: LoadStatus.loading),
        const ForgotPasswordState(sent: true),
        const ForgotPasswordState(status: LoadStatus.loading, sent: true),
        const ForgotPasswordState(sent: true, resent: 1),
      ],
    );
  });

  group('SessionCubit', () {
    blocTest<SessionCubit, SessionState>(
      'an ended session keeps the email for sign-in',
      build: () => SessionCubit(repository),
      act: (c) => c
        ..signedIn(approvedAccount)
        ..expire(),
      expect: () => [
        const SessionState(account: approvedAccount),
        SessionState(expired: true, lastEmail: approvedAccount.email),
      ],
    );

    blocTest<SessionCubit, SessionState>(
      'signing in again clears the "session ended" banner',
      build: () => SessionCubit(repository),
      seed: () => const SessionState(expired: true, lastEmail: 'a@b.co'),
      act: (c) => c.signedIn(approvedAccount),
      expect: () => [const SessionState(account: approvedAccount)],
    );
  });
}
