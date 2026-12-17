import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/month_calendar.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/pages/times_page.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// «أوقات المواعيد» (phase 8) on the mock clinic, Sunday 6 December at
/// 2:20 pm. Dr Fahad has two app bookings and one phone booking on
/// Monday 7 December; Dr Noura is off on Wednesday 9 December.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  /// The page builds lazily: scroll it until [finder] exists.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isNotEmpty) return;
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(TimesPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder tab(String label) =>
      find.descendant(of: find.byType(AppTabBar), matching: find.text(label));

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
    await tap(tester, tab(ar ? 'المزيد' : 'More'));
    await tap(tester, find.text(ar ? 'أوقات المواعيد' : 'Appointment times'));
  }

  bool branchChanged() {
    final state = sl<BranchCubit>().state;
    return state.branches
        .firstWhere((b) => b.id == state.selectedId)
        .hasChanges;
  }

  testWidgets('Dr Fahad first, with his two specialities and his week', (
    tester,
  ) async {
    await start(tester);
    expect(find.byType(TimesPage), findsOneWidget);
    expect(find.textContaining('ما في مدة ثابتة'), findsOneWidget);
    expect(find.text('د. فهد الرشيدي'), findsOneWidget);
    expect(find.text('تخصصين'), findsOneWidget);
    expect(find.text('طب الأسنان العام'), findsOneWidget);
    expect(find.text('أوقات الأسبوع'), findsOneWidget);
    expect(find.textContaining('في إجازة لين'), findsNothing);
  });

  testWidgets('copying Sunday is saved as a draft', (tester) async {
    await start(tester);
    await tap(tester, find.text('نسخ أوقات الأحد لكل الأيام'));
    expect(
      find.text('انسخت أوقات الأحد لكل الأيام اللي يداوم فيها'),
      findsOneWidget,
    );
    expect(branchChanged(), isTrue);
  });

  testWidgets('Dr Noura\'s day off has no booking and can be deleted', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('د. نورة الشمري'));
    final day = find.text('الأربعاء ٩ ديسمبر · ما يداوم');
    await reveal(tester, day);
    expect(day, findsOneWidget);
    expect(find.text('بلا مواعيد'), findsOneWidget);
    await tap(tester, find.byTooltip('حذف الإجازة'));
    expect(find.text('انحذفت الإجازة'), findsOneWidget);
    expect(day, findsNothing);
    expect(branchChanged(), isTrue);
  });

  testWidgets('leave on Monday: cancel the app bookings, then save it', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('+ إضافة إجازة'));
    expect(find.text('إضافة إجازة'), findsOneWidget);

    // Both dates are required.
    await tap(tester, find.text('+ إضافة إجازة').last);
    expect(find.text('انضافت الإجازة'), findsNothing);

    await tap(tester, find.text('من'));
    await tap(
      tester,
      find.descendant(of: find.byType(MonthCalendar), matching: find.text('٧')),
    );
    expect(
      find.text('عند الطبيب ٣ مواعيد محجوزة خلال فترة الإجازة'),
      findsOneWidget,
    );
    expect(find.text('حجز من البرنامج'), findsOneWidget);
    expect(find.text('حجز بالتلفون'), findsOneWidget);
    expect(find.textContaining('حصة الدوسري'), findsOneWidget);

    await tap(tester, find.text('إلغاء مواعيدهم'));
    await tap(tester, find.text('تأكيد إلغاء مواعيدهم (٢)'));
    expect(
      find.text('اكتب سبب الإلغاء. يوصل لكل مريض مع إشعار الإلغاء.'),
      findsOneWidget,
    );
    final reason = find.descendant(
      of: find.byType(AppTextField),
      matching: find.byType(TextField),
    );
    await tester.enterText(reason, 'الطبيب في إجازة.');
    await tester.pumpAndSettle();
    await tap(tester, find.text('تأكيد إلغاء مواعيدهم (٢)'));
    // The phone booking stays: the clinic calls them itself.
    expect(
      find.text('عند الطبيب موعد محجوز خلال فترة الإجازة'),
      findsOneWidget,
    );
    expect(find.text('حجز من البرنامج'), findsNothing);

    await tap(tester, find.text('+ إضافة إجازة').last);
    expect(find.text('انضافت الإجازة'), findsOneWidget);
    expect(find.text('الاثنين ٧ ديسمبر · ما يداوم'), findsOneWidget);
    expect(find.text('حجز من البرنامج: ٠ · حجز بالتلفون: ١'), findsOneWidget);
    expect(branchChanged(), isTrue);

    // «المواعيد» lists what is left on those days.
    await tap(tester, find.text('المواعيد'));
    expect(find.text('مواعيد بأيام الإجازة'), findsOneWidget);
    expect(find.text('العيادة تتواصل معاهم بنفسها.'), findsOneWidget);
  });

  testLayouts('Times fit', (tester, layout) async {
    await start(tester, layout: layout);
    expect(tester.takeException(), isNull);
    final ar = layout.locale.languageCode == 'ar';
    await tap(tester, find.text(ar ? '+ إضافة إجازة' : '+ Add leave'));
    expect(tester.takeException(), isNull);
  });
}
