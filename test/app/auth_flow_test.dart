import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/features/auth/data/datasources/fake_auth_data_source.dart';
import 'package:urclinic_clinic_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/cubit/register_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// The whole auth flow on the mock data, through the real router.
void main() {
  setUpAll(initLocalizationForTests);

  late SessionCubit session;
  setUp(() {
    sl
      ..registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
          FakeAuthDataSource(
            bundle: AuthTestAssetBundle(),
            latency: Duration.zero,
          ),
        ),
      )
      ..registerFactory(() => SignInCubit(sl()))
      ..registerFactory(() => RegisterCubit(sl()))
      ..registerFactory(() => ForgotPasswordCubit(sl()));
    registerShellFakes();
    session = SessionCubit(sl());
  });
  tearDown(sl.reset);

  Future<void> start(WidgetTester tester) async {
    tester.setLayout(size: defaultViewport);
    await tester.pumpWidget(
      localizedTestRoot(
        locale: const Locale('ar'),
        child: App(session: session),
      ),
    );
    await tester.pumpUntilLocalized();
    await tester.pumpAndSettle();
  }

  Future<void> signIn(
    WidgetTester tester,
    String email,
    String password,
  ) async {
    await tester.enterText(find.byType(EditableText).at(0), email);
    await tester.enterText(find.byType(EditableText).at(1), password);
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
  }

  testWidgets('signed out opens sign-in; the approved clinic lands on Today', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('تسجيل الدخول'), findsOneWidget);

    await signIn(tester, 'info@alnoordental.com.kw', 'Alnoor@2026');
    expect(session.state.isSignedIn, isTrue);
    expect(find.text('اليوم'), findsWidgets);
    expect(find.text('تسجيل الدخول'), findsNothing);
  });

  testWidgets('a clinic waiting for approval sees PendingApproval', (
    tester,
  ) async {
    await start(tester);
    await signIn(tester, 'reception@alshifa-clinic.com.kw', 'Shifa@2026');
    expect(find.text('طلبك قيد المراجعة'), findsOneWidget);
    expect(find.text('مجمع الشفاء الطبي'), findsOneWidget);

    await tester.tap(find.text('رجوع لتسجيل الدخول'));
    await tester.pumpAndSettle();
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('register → pending; back goes to sign-in', (tester) async {
    await start(tester);
    await tester.tap(find.text('سجّل عيادتك'));
    await tester.pumpAndSettle();
    expect(find.text('أرسل طلب التسجيل'), findsOneWidget);

    await tester.enterText(
      find.byType(EditableText).at(0),
      'مركز الريان الطبي',
    );
    await tester.enterText(
      find.byType(EditableText).at(1),
      'info@alrayyan.com.kw',
    );
    await tester.enterText(find.byType(EditableText).at(2), 'Rayyan@2026');
    await tester.tap(find.text('أرسل طلب التسجيل'));
    await tester.pumpAndSettle();
    expect(find.text('طلبك قيد المراجعة'), findsOneWidget);
    expect(find.text('مركز الريان الطبي'), findsOneWidget);
  });

  testWidgets('forgot password carries the typed email and comes back', (
    tester,
  ) async {
    await start(tester);
    await tester.enterText(
      find.byType(EditableText).at(0),
      'info@alnoordental.com.kw',
    );
    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();
    expect(find.text('استعادة كلمة المرور'), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'info@alnoordental.com.kw',
    );

    await tester.tap(find.text('رجوع'));
    await tester.pumpAndSettle();
    expect(find.text('تسجيل الدخول'), findsOneWidget);
  });

  testWidgets('an ended session returns to sign-in, then to the same tab', (
    tester,
  ) async {
    await start(tester);
    await signIn(tester, 'info@alnoordental.com.kw', 'Alnoor@2026');
    // The tab, not Today's «الجدول» link.
    await tester.tap(find.text('الجدول').last);
    await tester.pumpAndSettle();

    session.expire();
    await tester.pumpAndSettle();
    expect(
      find.text('انتهت الجلسة على هالجهاز. ادخل مرة ثانية عشان تكمل.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(EditableText).at(1), 'Alnoor@2026');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();
    // Back on Schedule: its doctor card shows.
    expect(find.text('الطبيب'), findsOneWidget);
  });
}
