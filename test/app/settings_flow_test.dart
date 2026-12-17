import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/data/datasources/fake_branch_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/domain/repositories/branch_repository.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/pages/settings_page.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

class _MockBranches extends Mock implements BranchRepository {}

/// «الإعدادات» (phase 10) on the mock clinic, Sunday 6 December 2026,
/// Hawalli.
void main() {
  setUpAll(initLocalizationForTests);

  late MockAuthRepository auth;
  setUp(() {
    registerShellFakes();
    auth = MockAuthRepository();
    sl.registerSingleton<AuthRepository>(auth);
  });
  tearDown(sl.reset);

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isNotEmpty) return;
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(SettingsPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Finder field(String label) =>
      find.byWidgetPredicate((w) => w is AppTextField && w.label == label);

  Future<void> type(WidgetTester tester, String label, String text) async {
    await reveal(tester, field(label));
    final input = find.descendant(
      of: field(label).first,
      matching: find.byType(TextField),
    );
    await tester.ensureVisible(input);
    await tester.enterText(input, text);
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester, {LayoutCase? layout}) async {
    final l =
        layout ??
        (locale: AppLocales.arabic, size: defaultViewport, textScale: 1.0);
    tester.setLayout(size: l.size, textScale: l.textScale);
    await tester.pumpWidget(
      localizedTestRoot(
        locale: l.locale,
        child: App(
          session: SessionCubit(MockAuthRepository())
            ..signedIn(approvedAccount),
        ),
      ),
    );
    await tester.pumpUntilLocalized();
    await tester.pumpAndSettle();
    final ar = l.locale.languageCode == 'ar';
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(ar ? 'المزيد' : 'More'),
      ),
    );
    await tester.pumpAndSettle();
    final settings = find.text(ar ? 'الإعدادات' : 'Settings');
    await tester.ensureVisible(settings);
    await tester.pumpAndSettle();
    await tester.tap(settings);
    await tester.pumpAndSettle();
  }

  testWidgets('shows the account, the password and the two requests', (
    tester,
  ) async {
    await start(tester);
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.text('الحساب'), findsOneWidget);
    expect(find.text('عيادة النور للأسنان'), findsWidgets);
    expect(find.text('Alnoor Dental Clinic'), findsOneWidget);
    expect(find.text(approvedAccount.email), findsOneWidget);
    expect(find.text('تغيير كلمة المرور'), findsWidgets);
    await reveal(tester, find.text('طلب حذف الفرع'));
    expect(find.text('طلب تجميد الفرع'), findsOneWidget);
    expect(find.text('طلب حذف الفرع'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
  });

  testWidgets(
    'email change shows field errors and updates the signed-in account',
    (tester) async {
      final success = Completer<Result<ClinicAccount>>();
      const updated = ClinicAccount(
        email: 'new@example.test',
        clinicName: 'Clinic',
        status: AccountStatus.approved,
      );
      when(
        () => auth.changeEmail(
          email: 'taken@example.test',
          current: 'old-password',
        ),
      ).thenAnswer(
        (_) async => const Err(ValidationFailure(serverMessage: 'email_taken')),
      );
      when(
        () => auth.changeEmail(email: updated.email, current: 'old-password'),
      ).thenAnswer((_) => success.future);
      await start(tester);
      await tap(tester, find.widgetWithText(AppButton, 'تغيير الإيميل'));
      final save = find.widgetWithText(AppButton, 'حفظ البريد الإلكتروني');
      const newEmail = 'البريد الإلكتروني الجديد';
      final currentPassword = find.byWidgetPredicate(
        (w) =>
            w is AppTextField && w.label == 'كلمة المرور الحالية' && w.required,
      );
      await type(tester, newEmail, 'taken@example.test');
      await tester.enterText(
        find.descendant(of: currentPassword, matching: find.byType(TextField)),
        'old-password',
      );
      await tap(tester, save);
      expect(tester.widget<AppTextField>(field(newEmail)).errorText, isNotNull);

      await type(tester, newEmail, updated.email);
      await tap(tester, save);
      expect(tester.widget<AppTextField>(field(newEmail)).readOnly, isTrue);
      success.complete(const Ok(updated));
      await tester.pumpAndSettle();

      final settings = tester.element(find.byType(SettingsPage));
      expect(BlocProvider.of<SessionCubit>(settings).state.account, updated);
      expect(find.text(updated.email), findsOneWidget);
    },
  );

  testWidgets('a freeze request asks first, waits, and can be cancelled', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('طلب تجميد الفرع'));
    expect(find.text('تجميد «عيادة النور للأسنان – حولي»؟'), findsOneWidget);
    // Back leaves the request unsent.
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(find.text('الطلب عند الإدارة'), findsNothing);

    await tap(tester, find.text('طلب تجميد الفرع'));
    await tester.tap(find.text('أرسل طلب التجميد'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('الطلب عند الإدارة'));
    expect(find.text('الطلب عند الإدارة'), findsOneWidget);
    expect(
      find.text(
        'أرسلتوا الطلب الأحد ٦ ديسمبر. الفرع يشتغل عادي لين توافق الإدارة.',
      ),
      findsOneWidget,
    );
    expect(find.text('طلب تجميد الفرع'), findsNothing);
    expect(sl<BranchCubit>().state.selected!.freeze, FreezeRequest.pending);

    await tap(tester, find.text('إلغاء الطلب'));
    expect(find.text('طلب تجميد الفرع'), findsOneWidget);
    expect(sl<BranchCubit>().state.selected!.freeze, FreezeRequest.none);
  });

  testWidgets('a delete request names the branch and keeps it working', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('طلب حذف الفرع'));
    expect(find.text('حذف «عيادة النور للأسنان – حولي»؟'), findsOneWidget);
    expect(find.text('عندكم سنتين', findRichText: true), findsNothing);
    await tester.tap(find.text('أرسل طلب الحذف'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('الطلب عند الإدارة'));
    expect(find.text('الطلب عند الإدارة'), findsOneWidget);
    expect(
      sl<BranchCubit>().state.selected!.lifecycle,
      BranchLifecycle.published,
    );
    // The freeze is another request: it can still be sent (R52).
    await tap(tester, find.text('طلب تجميد الفرع'));
    expect(find.text('أرسل طلب التجميد'), findsOneWidget);
  });

  testWidgets('the admin refused both: each section says so (R52)', (
    tester,
  ) async {
    await tester.runAsync(
      () => sl<FakeBranchDataSource>().answer(
        'hawalli',
        request: BranchRequest.deleteRejected,
        requestedOn: DateTime(2026, 11, 3),
        freeze: FreezeRequest.rejected,
        freezeRequestedOn: DateTime(2026, 11, 1),
      ),
    );
    await start(tester);
    await reveal(tester, find.text('طلب جديد'));
    expect(find.text('رفضت الإدارة الطلب'), findsNWidgets(2));
    expect(
      find.text(
        'رفضت الإدارة طلب التجميد اللي أرسلتوه الأحد ١ نوفمبر. الفرع يشتغل عادي، وتقدرون تقدمون طلب جديد.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'رفضت الإدارة طلب الحذف اللي أرسلتوه الثلاثاء ٣ نوفمبر. الفرع باقي يشتغل عادي.',
      ),
      findsOneWidget,
    );
    expect(find.text('طلب جديد'), findsNWidgets(2));
  });

  testWidgets('approved: the visits left, the last one, and cancel', (
    tester,
  ) async {
    await tester.runAsync(
      () => sl<FakeBranchDataSource>().answer(
        'hawalli',
        request: BranchRequest.deleteApproved,
        approval: DeleteApproval(
          remaining: 3,
          last: DateTime(2026, 12, 10, 16, 30),
        ),
      ),
    );
    await start(tester);
    // The bar on top says the same: look for what only the section has.
    await reveal(tester, find.text('موافق عليه'));
    expect(find.text('موافق عليه'), findsOneWidget);
    expect(find.text('٣ مواعيد'), findsOneWidget);
    expect(find.text('الخميس ١٠ ديسمبر · ٤:٣٠ مساءً'), findsOneWidget);
    await tap(tester, find.text('إلغاء الطلب'));
    expect(find.text('وافقت الإدارة على حذف الفرع'), findsNothing);
    expect(find.text('طلب حذف الفرع'), findsOneWidget);
  });

  testWidgets('the clinic name is saved and every header follows', (
    tester,
  ) async {
    await start(tester);
    await type(tester, 'اسم العيادة بالعربي', '  ');
    await tap(tester, find.text('حفظ اسم العيادة'));
    expect(find.text('اكتب اسم العيادة بالعربي'), findsOneWidget);
    await type(tester, 'اسم العيادة بالعربي', 'مجمع النور');
    expect(find.text('اكتب اسم العيادة بالعربي'), findsNothing);
    await tap(tester, find.text('حفظ اسم العيادة'));
    expect(sl<BranchCubit>().state.clinicName!.ar, 'مجمع النور');
    expect(find.text('مجمع النور – حولي'), findsOneWidget);
  });

  testWidgets('the password: every field, a match, then it changes', (
    tester,
  ) async {
    when(
      () => auth.changePassword(
        current: any(named: 'current'),
        next: any(named: 'next'),
      ),
    ).thenAnswer((_) async => const Ok(null));
    await start(tester);
    final save = find.widgetWithText(AppButton, 'تغيير كلمة المرور');
    await tap(tester, save);
    expect(find.text('اكتب كلمة المرور الحالية'), findsOneWidget);
    expect(find.text('اكتب كلمة المرور الجديدة'), findsOneWidget);
    expect(find.text('أكّد كلمة المرور الجديدة'), findsOneWidget);

    await type(tester, 'كلمة المرور الحالية', 'old-pass');
    await type(tester, 'كلمة المرور الجديدة', 'new-pass-1');
    await type(tester, 'تأكيد كلمة المرور الجديدة', 'new-pass-2');
    await tap(tester, save);
    expect(find.text('التأكيد مو نفس كلمة المرور الجديدة'), findsOneWidget);
    verifyNever(
      () => auth.changePassword(
        current: any(named: 'current'),
        next: any(named: 'next'),
      ),
    );

    await type(tester, 'تأكيد كلمة المرور الجديدة', 'new-pass-1');
    await tap(tester, save);
    verify(
      () => auth.changePassword(current: 'old-pass', next: 'new-pass-1'),
    ).called(1);
    expect(find.text('تغيّرت كلمة المرور'), findsOneWidget);
  });

  testWidgets('a wrong current password is shown on its own field', (
    tester,
  ) async {
    when(
      () => auth.changePassword(
        current: any(named: 'current'),
        next: any(named: 'next'),
      ),
    ).thenAnswer(
      (_) async => const Err(
        ValidationFailure(
          code: 'password_invalid',
          fieldCodes: {
            'current': ['wrong'],
          },
        ),
      ),
    );
    await start(tester);
    await type(tester, 'كلمة المرور الحالية', 'old-pass');
    await type(tester, 'كلمة المرور الجديدة', 'new-pass-1');
    await type(tester, 'تأكيد كلمة المرور الجديدة', 'new-pass-1');
    await tap(tester, find.widgetWithText(AppButton, 'تغيير كلمة المرور'));
    expect(find.text('كلمة المرور الحالية غلط'), findsOneWidget);
  });

  testWidgets('the last branch asks for an acknowledgement first', (
    tester,
  ) async {
    final branches = _MockBranches();
    const only = Branch(
      id: 'only',
      name: LocalizedName(ar: 'حولي', en: 'Hawalli'),
      lifecycle: BranchLifecycle.published,
    );
    when(() => branches.load()).thenAnswer(
      (_) async => const Ok(
        ClinicBranches(
          clinicName: LocalizedName(ar: 'عيادة النور', en: 'Alnoor'),
          branches: [only],
        ),
      ),
    );
    when(() => branches.requestDelete('only')).thenAnswer(
      (_) async => Ok(only.copyWith(request: BranchRequest.deletePending)),
    );
    await sl.unregister<BranchCubit>();
    sl.registerLazySingleton<BranchCubit>(() => BranchCubit(branches));
    await start(tester);
    await tap(tester, find.text('طلب حذف الفرع'));
    expect(find.text('حذف آخر فرع في الحساب'), findsOneWidget);
    expect(find.textContaining('هو آخر فرع'), findsOneWidget);
    // Sending waits for the box.
    await tester.tap(find.text('أرسل طلب الحذف'));
    await tester.pumpAndSettle();
    verifyNever(() => branches.requestDelete('only'));
    expect(
      find.text('زر الإرسال يشتغل بعد ما تأشّر على الإقرار.'),
      findsOneWidget,
    );
    await tester.tap(find.text('فاهم إن حساب العيادة كله بينحذف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أرسل طلب الحذف'));
    await tester.pumpAndSettle();
    verify(() => branches.requestDelete('only')).called(1);
  });

  testLayouts('settings fit', (tester, layout) async {
    await start(tester, layout: layout);
    expect(tester.takeException(), isNull);
    final ar = layout.locale.languageCode == 'ar';
    // Top to bottom: the page builds lazily and only scrolls down here.
    await tap(tester, find.text(ar ? 'طلب تجميد الفرع' : 'Request freeze'));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(ar ? 'تراجع' : 'Go back'));
    await tester.pumpAndSettle();
    await tap(
      tester,
      find.text(ar ? 'طلب حذف الفرع' : 'Request branch deletion'),
    );
    expect(tester.takeException(), isNull);
  });
}
