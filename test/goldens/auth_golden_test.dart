import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/pages/forgot_password_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/pending/pages/pending_approval_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/cubit/register_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/pages/register_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/pages/sign_in_page.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/golden.dart';
import '../helpers/pump_app.dart';

/// Wrong details on sign-in; every reset link "sends".
class _Repository implements AuthRepository {
  @override
  Future<Result<ClinicAccount>> signIn({
    required String email,
    required String password,
  }) async => const Err(UnauthorizedFailure());

  @override
  Future<Result<ClinicAccount>> register({
    required String clinicName,
    required String email,
    required String password,
  }) async => const Ok(pendingAccount);

  @override
  Future<Result<void>> sendResetLink(String email) async => const Ok(null);

  @override
  Future<Result<void>> changePassword({
    required String current,
    required String next,
  }) async => const Ok(null);

  @override
  Future<Result<ClinicAccount>> currentAccount() async =>
      const Ok(approvedAccount);

  @override
  Future<Result<ClinicAccount>> changeEmail({
    required String email,
    required String current,
  }) async => const Ok(approvedAccount);

  @override
  Future<Result<void>> signOut() async => const Ok(null);
}

typedef _Act = Future<void> Function(WidgetTester tester);

/// One drawn state: the page and what the user did to reach it.
typedef _State = ({String name, Widget Function() page, _Act? act});

Future<void> _tapButton(WidgetTester tester) async {
  await tester.tap(find.byType(TextButton).last);
  await tester.pumpAndSettle();
}

final _repository = _Repository();

Widget _signIn({SessionCubit? session}) => BlocProvider.value(
  value: session ?? SessionCubit(_repository),
  child: BlocProvider(
    create: (_) => SignInCubit(_repository),
    child: SignInPage(
      onForgotPassword: (_) {},
      onRegister: () {},
      onPending: (_) {},
    ),
  ),
);

Widget _register() => BlocProvider(
  create: (_) => RegisterCubit(_repository),
  child: RegisterPage(onBack: () {}, onSignIn: () {}, onSent: (_) {}),
);

Widget _forgot() => BlocProvider(
  create: (_) => ForgotPasswordCubit(_repository),
  child: ForgotPasswordPage(onBack: () {}, initialEmail: approvedAccount.email),
);

final List<_State> _states = [
  (name: 'sign_in', page: _signIn, act: null),
  (name: 'sign_in_errors', page: _signIn, act: _tapButton),
  (
    name: 'sign_in_failed',
    page: _signIn,
    act: (tester) async {
      await tester.enterText(
        find.byType(EditableText).first,
        approvedAccount.email,
      );
      await tester.enterText(find.byType(EditableText).last, 'Alnoor2026');
      await _tapButton(tester);
    },
  ),
  (
    name: 'session_expired',
    page: () => _signIn(
      session: SessionCubit(_repository)
        ..signedIn(approvedAccount)
        ..expire(),
    ),
    act: null,
  ),
  (name: 'forgot_password', page: _forgot, act: null),
  (name: 'forgot_password_sent', page: _forgot, act: _tapButton),
  (name: 'register', page: _register, act: null),
  (name: 'register_errors', page: _register, act: _tapButton),
  (
    name: 'pending_approval',
    page: () => PendingApprovalPage(account: pendingAccount, onBack: () {}),
    act: null,
  ),
];

void main() {
  setUpAll(initLocalizationForTests);

  for (final state in _states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'auth: ${state.name} (${locale.languageCode})',
        fileName: 'auth_${state.name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await state.act?.call(tester);
        },
        builder: () =>
            goldenRoot(locale: locale, page: true, child: state.page()),
      );
    }
  }
}
