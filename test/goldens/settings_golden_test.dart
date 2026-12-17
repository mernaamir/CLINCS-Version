import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_new_branch_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_settings_page.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/branches/data/datasources/fake_branch_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

typedef _Act = Future<void> Function(WidgetTester tester, bool ar);

/// «الإعدادات» and «فرع جديد» on the mock clinic at 2:20 pm (phase 10):
/// Hawalli with the admin's answers played through the fake.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(() {
    registerShellFakes();
    sl.registerSingleton<AuthRepository>(MockAuthRepository());
  });
  tearDown(sl.reset);

  /// [child] with [branchId] chosen once the branches load; [answer] is
  /// what the admin has done to it by then.
  Widget withBranches(
    Widget child, {
    String branchId = 'hawalli',
    Future<void> Function(FakeBranchDataSource admin)? answer,
  }) {
    final branches = sl<BranchCubit>();
    () async {
      await answer?.call(sl<FakeBranchDataSource>());
      await branches.load();
      branches.select(branchId);
    }();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: branches),
        BlocProvider.value(value: signedInSession()),
      ],
      child: ScaffoldMessenger(
        child: Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => Scaffold(body: child)),
        ),
      ),
    );
  }

  Widget settings({
    Future<void> Function(FakeBranchDataSource admin)? answer,
  }) => withBranches(
    const ShellSettingsPage(root: AppRoutes.more),
    answer: answer,
  );

  Widget newBranch({String branchId = 'hawalli', bool creating = true}) =>
      withBranches(
        ShellNewBranchPage(root: AppRoutes.more, creating: creating),
        branchId: branchId,
      );

  /// The pages build lazily: drag until [finder] exists, then show it.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    for (var i = 0; finder.evaluate().isEmpty && i < 40; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await scrollTo(tester, finder);
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  final states = <(String, Widget Function(), _Act?)>[
    ('settings', settings, null),
    (
      'settings_freeze_pending',
      () => settings(),
      (tester, ar) async {
        await tap(tester, find.text(ar ? 'طلب تجميد الفرع' : 'Request freeze'));
        await tester.tap(
          find.text(ar ? 'أرسل طلب التجميد' : 'Send freeze request'),
        );
        await tester.pumpAndSettle();
        await scrollTo(
          tester,
          find.text(ar ? 'إلغاء الطلب' : 'Cancel request'),
        );
      },
    ),
    (
      'settings_delete_pending',
      () => settings(
        answer: (admin) => admin.answer(
          'hawalli',
          request: BranchRequest.deletePending,
          requestedOn: DateTime(2026, 11, 2),
        ),
      ),
      (tester, ar) =>
          scrollTo(tester, find.text(ar ? 'إلغاء الطلب' : 'Cancel request')),
    ),
    (
      'settings_rejected',
      () => settings(
        answer: (admin) => admin.answer(
          'hawalli',
          request: BranchRequest.deleteRejected,
          requestedOn: DateTime(2026, 11, 3),
          freeze: FreezeRequest.rejected,
          freezeRequestedOn: DateTime(2026, 11, 1),
        ),
      ),
      (tester, ar) =>
          scrollTo(tester, find.text(ar ? 'تسجيل الخروج' : 'Log out')),
    ),
    (
      'settings_delete_approved',
      () => settings(
        answer: (admin) => admin.answer(
          'hawalli',
          request: BranchRequest.deleteApproved,
          approval: DeleteApproval(
            remaining: 3,
            last: DateTime(2026, 12, 10, 16, 30),
          ),
        ),
      ),
      (tester, ar) =>
          scrollTo(tester, find.text(ar ? 'موافق عليه' : 'Approved')),
    ),
    (
      'settings_password_errors',
      settings,
      (tester, ar) async {
        await tap(
          tester,
          find.widgetWithText(
            AppButton,
            ar ? 'تغيير كلمة المرور' : 'Change password',
          ),
        );
      },
    ),
    (
      'settings_freeze_sheet',
      settings,
      (tester, ar) =>
          tap(tester, find.text(ar ? 'طلب تجميد الفرع' : 'Request freeze')),
    ),
    (
      'settings_delete_sheet',
      settings,
      (tester, ar) async {
        await scrollTo(
          tester,
          find.text(ar ? 'طلب حذف الفرع' : 'Request branch deletion'),
        );
        await tester.tap(
          find.text(ar ? 'طلب حذف الفرع' : 'Request branch deletion'),
        );
        await tester.pumpAndSettle();
      },
    ),
    ('new_branch', newBranch, null),
    (
      'new_branch_errors',
      newBranch,
      (tester, ar) => tap(tester, find.text(ar ? 'حفظ الفرع' : 'Save branch')),
    ),
  ];
  for (final (name, page, act) in states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'settings: $name (${locale.languageCode})',
        fileName: '${name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await act?.call(tester, locale == AppLocales.arabic);
        },
        builder: () => goldenRoot(locale: locale, page: true, child: page()),
      );
    }
  }
}
