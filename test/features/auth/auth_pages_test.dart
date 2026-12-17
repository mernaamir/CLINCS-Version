import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/pages/forgot_password_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/pending/pages/pending_approval_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/cubit/register_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/pages/register_page.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/pages/sign_in_page.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(initLocalizationForTests);

  late MockAuthRepository repository;
  late SessionCubit session;
  setUp(() {
    repository = MockAuthRepository();
    session = SessionCubit(repository);
  });

  Widget withSession(Widget child) =>
      BlocProvider.value(value: session, child: child);

  Widget signIn({ValueChanged<ClinicAccount>? onPending}) => withSession(
    BlocProvider(
      create: (_) => SignInCubit(repository),
      child: SignInPage(
        onForgotPassword: (_) {},
        onRegister: () {},
        onPending: onPending ?? (_) {},
      ),
    ),
  );

  Widget register({ValueChanged<ClinicAccount>? onSent}) => BlocProvider(
    create: (_) => RegisterCubit(repository),
    child: RegisterPage(
      onBack: () {},
      onSignIn: () {},
      onSent: onSent ?? (_) {},
    ),
  );

  Widget forgot() => BlocProvider(
    create: (_) => ForgotPasswordCubit(repository),
    child: ForgotPasswordPage(onBack: () {}, initialEmail: 'a@b.co'),
  );

  Finder field(String label) =>
      find.ancestor(of: find.text(label), matching: find.byType(Column)).first;

  Future<void> type(WidgetTester tester, int index, String text) =>
      tester.enterText(find.byType(EditableText).at(index), text);

  group('layouts', () {
    testLayouts('sign in with errors and a banner fits', (tester, l) async {
      session.expire();
      await tester.pumpLocalized(
        signIn(),
        locale: l.locale,
        size: l.size,
        textScale: l.textScale,
      );
      await tester.tap(find.byType(TextButton).last);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testLayouts('register with errors fits', (tester, l) async {
      await tester.pumpLocalized(
        register(),
        locale: l.locale,
        size: l.size,
        textScale: l.textScale,
      );
      await tester.tap(find.byType(TextButton).last);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testLayouts('reset link sent fits', (tester, l) async {
      when(
        () => repository.sendResetLink(any()),
      ).thenAnswer((_) async => const Ok(null));
      await tester.pumpLocalized(
        forgot(),
        locale: l.locale,
        size: l.size,
        textScale: l.textScale,
      );
      await tester.tap(find.byType(TextButton).last);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testLayouts('pending approval fits', (tester, l) async {
      await tester.pumpLocalized(
        PendingApprovalPage(account: pendingAccount, onBack: () {}),
        locale: l.locale,
        size: l.size,
        textScale: l.textScale,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('sign in', () {
    testWidgets('empty fields name themselves (LoginErrors)', (tester) async {
      await tester.pumpLocalized(signIn());
      await tester.tap(find.text('دخول'));
      await tester.pump();
      expect(find.text('اكتب الإيميل'), findsOneWidget);
      expect(find.text('اكتب كلمة المرور'), findsOneWidget);

      await type(tester, 0, 'a');
      await tester.pump();
      expect(find.text('اكتب الإيميل'), findsNothing);
      expect(find.text('اكتب كلمة المرور'), findsOneWidget);
    });

    testWidgets('wrong details: banner, email kept, password cleared', (
      tester,
    ) async {
      when(
        () => repository.signIn(email: 'a@b.co', password: 'nope'),
      ).thenAnswer((_) async => const Err(UnauthorizedFailure()));
      await tester.pumpLocalized(signIn());
      await type(tester, 0, 'a@b.co');
      await type(tester, 1, 'nope');
      await tester.tap(find.text('دخول'));
      await tester.pump();
      await tester.pump();

      expect(
        find.text('الإيميل أو كلمة المرور غلط. تأكد منهم وحاول مرة ثانية.'),
        findsOneWidget,
      );
      final texts = tester
          .widgetList<EditableText>(find.byType(EditableText))
          .map((e) => e.controller.text)
          .toList();
      expect(texts, ['a@b.co', '']);
    });

    testWidgets('an approved clinic is signed in', (tester) async {
      when(
        () => repository.signIn(email: 'a@b.co', password: 'x'),
      ).thenAnswer((_) async => const Ok(approvedAccount));
      await tester.pumpLocalized(signIn());
      await type(tester, 0, 'a@b.co');
      await type(tester, 1, 'x');
      await tester.tap(find.text('دخول'));
      await tester.pump();
      await tester.pump();
      expect(session.state.account, approvedAccount);
    });

    testWidgets('a pending clinic goes to PendingApproval (R60)', (
      tester,
    ) async {
      ClinicAccount? pending;
      when(
        () => repository.signIn(email: 'a@b.co', password: 'x'),
      ).thenAnswer((_) async => const Ok(pendingAccount));
      await tester.pumpLocalized(signIn(onPending: (a) => pending = a));
      await type(tester, 0, 'a@b.co');
      await type(tester, 1, 'x');
      await tester.tap(find.text('دخول'));
      await tester.pump();
      await tester.pump();
      expect(pending, pendingAccount);
      expect(session.state.isSignedIn, isFalse);
    });

    testWidgets('an ended session explains why and keeps the email', (
      tester,
    ) async {
      session
        ..signedIn(approvedAccount)
        ..expire();
      await tester.pumpLocalized(signIn());
      expect(
        find.text('انتهت الجلسة على هالجهاز. ادخل مرة ثانية عشان تكمل.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .controller
            .text,
        approvedAccount.email,
      );
    });
  });

  group('register', () {
    testWidgets('checks every field on send', (tester) async {
      await tester.pumpLocalized(register());
      await type(tester, 1, 'name@');
      await tester.tap(find.text('أرسل طلب التسجيل'));
      await tester.pump();
      expect(find.text('اكتب اسم العيادة'), findsOneWidget);
      expect(find.text('الإيميل مو صحيح، تأكد منه'), findsOneWidget);
      expect(find.text('اكتب كلمة المرور'), findsOneWidget);
      // The helper hides while the email shows an error.
      expect(find.text('كل موظفين العيادة يدخلون بهذا الإيميل.'), findsNothing);
    });

    testWidgets('a sent request opens PendingApproval', (tester) async {
      ClinicAccount? sent;
      when(
        () => repository.register(
          clinicName: 'مجمع الشفاء الطبي',
          email: 'a@b.co',
          password: 'x',
        ),
      ).thenAnswer((_) async => const Ok(pendingAccount));
      await tester.pumpLocalized(register(onSent: (a) => sent = a));
      await type(tester, 0, 'مجمع الشفاء الطبي');
      await type(tester, 1, 'a@b.co');
      await type(tester, 2, 'x');
      await tester.tap(find.text('أرسل طلب التسجيل'));
      await tester.pump();
      await tester.pump();
      expect(sent, pendingAccount);
    });
  });

  testWidgets('every password field can show its text (N-06)', (tester) async {
    for (final page in [signIn(), register()]) {
      await tester.pumpLocalized(page);
      expect(find.bySemanticsLabel('إظهار كلمة المرور'), findsOneWidget);
    }
  });

  testWidgets('reset link: sent panel, then "send again" shows a toast', (
    tester,
  ) async {
    when(
      () => repository.sendResetLink('a@b.co'),
    ).thenAnswer((_) async => const Ok(null));
    await tester.pumpLocalized(forgot());
    await tester.tap(find.text('أرسل الرابط'));
    await tester.pump();
    await tester.pump();
    expect(find.text('انرسل الرابط'), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).readOnly,
      isTrue,
    );

    await tester.tap(find.text('ما وصلني، أرسل مرة ثانية'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('انرسل الرابط مرة ثانية'), findsOneWidget);
    verify(() => repository.sendResetLink('a@b.co')).called(2);
  });

  testWidgets('pending shows the clinic and its email', (tester) async {
    await tester.pumpLocalized(
      PendingApprovalPage(account: pendingAccount, onBack: () {}),
    );
    expect(find.text('بانتظار موافقة الإدارة'), findsOneWidget);
    expect(find.text('مجمع الشفاء الطبي'), findsOneWidget);
    expect(find.textContaining(pendingAccount.email), findsOneWidget);
    expect(field, isNotNull);
  });
}
