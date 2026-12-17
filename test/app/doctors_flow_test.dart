import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/pages/doctor_form_page.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/pages/doctors_page.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/cubit/schedule_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// «التخصصات والأطباء» (phase 8) on the mock clinic, Sunday 6 December at
/// 2:20 pm. Hawalli: Orthodontics (Dr Fahad), Cosmetic (Dr Fahad again),
/// General (Dr Sara), Paediatric (Dr Noura) and Surgery with no doctor.
/// Dr Fahad has bookings from Monday; Jahra's Dr Ali has none.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  /// The lists build lazily: scroll the open page until [finder] exists.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isNotEmpty) return;
    final form = find.byType(DoctorFormPage);
    final page = form.evaluate().isNotEmpty ? form : find.byType(DoctorsPage);
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(of: page, matching: find.byType(Scrollable))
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
    await tap(
      tester,
      find.text(ar ? 'التخصصات والأطباء' : 'Specialities & doctors'),
    );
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

  Finder inCard(String speciality, Finder finder) => find.descendant(
    of: find
        .ancestor(of: find.text(speciality), matching: find.byType(Material))
        .first,
    matching: finder,
  );

  group('Specialities & doctors', () {
    testWidgets('lists the specialities; the first one is open', (
      tester,
    ) async {
      await start(tester);
      expect(find.byType(DoctorsPage), findsOneWidget);
      expect(find.textContaining('«حدّث وانشر»'), findsOneWidget);
      expect(find.text('تقويم الأسنان'), findsOneWidget);
      expect(find.text('طبيب واحد · ٣ خدمات'), findsWidgets);
      expect(find.text('ما في أطباء · خدمتين'), findsOneWidget);
      // Open: its services, its doctor and where else he works.
      expect(find.text('تقويم معدني'), findsOneWidget);
      expect(find.text('د. فهد الرشيدي'), findsOneWidget);
      expect(
        find.text('استشاري · كمان في «طب الأسنان التجميلي»'),
        findsOneWidget,
      );
      expect(find.text('انقل أطباءه أو شيلهم أول'), findsOneWidget);
    });

    testWidgets('a speciality opens and closes', (tester) async {
      await start(tester);
      await tap(tester, find.text('تقويم الأسنان'));
      expect(find.text('تقويم معدني'), findsNothing);
      await tap(tester, find.text('طب الأسنان العام'));
      expect(find.text('د. سارة العنزي'), findsOneWidget);
      // Her only speciality: removing her is «حذف».
      expect(
        find.text('هذا تخصصه الوحيد. للشيل استخدم «حذف».'),
        findsOneWidget,
      );
    });

    testWidgets('adds a speciality and marks the branch changed', (
      tester,
    ) async {
      await start(tester);
      await tap(tester, find.text('+ إضافة تخصص'));
      // Both names are required.
      await tap(tester, find.text('إضافة'));
      expect(find.text('هالخانة مطلوبة'), findsNWidgets(2));
      await type(tester, 'الاسم بالعربي', 'زراعة الأسنان');
      await type(tester, 'الاسم بالإنجليزي', 'Dental implants');
      await tap(tester, find.text('إضافة'));
      expect(find.text('انضاف التخصص «زراعة الأسنان»'), findsOneWidget);
      expect(find.text('زراعة الأسنان'), findsOneWidget);
      final branch = sl<BranchCubit>().state;
      expect(
        branch.branches.firstWhere((b) => b.id == branch.selectedId).hasChanges,
        isTrue,
      );
    });

    testWidgets('adds and deletes a service', (tester) async {
      await start(tester);
      await tap(tester, find.text('+ إضافة خدمة'));
      expect(find.text('إضافة خدمة في «تقويم الأسنان»'), findsOneWidget);
      await type(tester, 'الاسم بالعربي', 'تقويم لساني');
      await type(tester, 'الاسم بالإنجليزي', 'Lingual braces');
      await tap(tester, find.text('إضافة'));
      expect(find.text('تقويم لساني'), findsOneWidget);
      // Orthodontics now has four, like General.
      expect(find.text('طبيب واحد · ٤ خدمات'), findsNWidgets(2));
      await tap(tester, find.byTooltip('حذف الخدمة تقويم معدني'));
      expect(find.text('انحذفت الخدمة «تقويم معدني»'), findsOneWidget);
      expect(find.text('تقويم معدني'), findsNothing);
    });

    testWidgets('removes Dr Fahad from one of his two specialities', (
      tester,
    ) async {
      await start(tester);
      await tap(tester, find.text('شيل من التخصص'));
      expect(
        find.text('انشال د. فهد الرشيدي من «تقويم الأسنان»'),
        findsOneWidget,
      );
      expect(find.text('ما في أطباء · ٣ خدمات'), findsOneWidget);
    });

    testWidgets('an empty speciality is deleted after a confirmation', (
      tester,
    ) async {
      await start(tester);
      await tap(tester, find.text('جراحة الفم والوجه والفكين'));
      await tap(
        tester,
        inCard('جراحة الفم والوجه والفكين', find.text('حذف التخصص')),
      );
      expect(
        find.text('حذف التخصص «جراحة الفم والوجه والفكين»؟'),
        findsOneWidget,
      );
      await tap(tester, find.text('حذف التخصص').last);
      expect(
        find.text('انحذف التخصص «جراحة الفم والوجه والفكين»'),
        findsOneWidget,
      );
    });

    testWidgets('links Dr Sara to surgery with one service', (tester) async {
      await start(tester);
      await tap(tester, find.text('جراحة الفم والوجه والفكين'));
      await tap(
        tester,
        inCard('جراحة الفم والوجه والفكين', find.text('+ إضافة طبيب هني')),
      );
      expect(
        find.text('إضافة طبيب في «جراحة الفم والوجه والفكين»'),
        findsOneWidget,
      );
      await tap(tester, find.text('د. سارة العنزي'));
      await tap(tester, find.text('خلع جراحي').last);
      await tap(tester, find.text('إضافة للتخصص'));
      expect(
        find.text('انضاف د. سارة العنزي لـ«جراحة الفم والوجه والفكين»'),
        findsOneWidget,
      );
      // Schedule lists her under both specialities.
      final sara = sl<ScheduleCubit>().state.doctors.firstWhere(
        (d) => d.id == 'd-sara',
      );
      expect(sara.specialities.map((s) => s.name.ar), [
        'طب الأسنان العام',
        'جراحة الفم والوجه والفكين',
      ]);
    });

    testWidgets('a new doctor: required fields, a certificate, a time', (
      tester,
    ) async {
      await start(tester);
      await tap(tester, find.text('+ إضافة طبيب'));
      await tap(tester, find.text('جراحة الفم والوجه والفكين').last);
      await tap(tester, find.text('متابعة'));
      await tap(tester, find.text('طبيب جديد'));
      expect(find.byType(DoctorFormPage), findsOneWidget);

      await tap(tester, find.text('حفظ'));
      expect(find.text('ما ينحفظ: في خانات مطلوبة فاضية.'), findsOneWidget);
      expect(find.text('اختار الجنس'), findsOneWidget);

      await type(tester, 'الاسم الكامل (عربي)', 'يوسف الكندري');
      await type(tester, 'الاسم بالإنجليزي', 'Yousef Alkandari');
      await type(tester, 'المسمى (عربي)', 'أخصائي');
      await type(tester, 'المسمى (إنجليزي)', 'Specialist');
      await tap(tester, find.text('ذكر'));
      await tap(tester, find.text('خلع ضرس العقل'));
      expect(find.text('في «جراحة الفم والوجه والفكين»'), findsOneWidget);
      await type(tester, 'بالعربي', 'أخصائي جراحة فم.');
      await type(tester, 'بالإنجليزي', 'Oral surgery specialist.');

      await tap(tester, find.text('+ إضافة شهادة'));
      await type(tester, 'اسم الشهادة بالعربي', 'بكالوريوس طب الأسنان');
      await tap(tester, find.text('حفظ'));
      expect(
        find.text('ما ينحفظ: الشهادة ١ ناقصة اسمها بالإنجليزي.'),
        findsOneWidget,
      );
      expect(
        find.text('اكتب الاسم بالإنجليزي، أو احذف هالشهادة.'),
        findsOneWidget,
      );
      await type(
        tester,
        'اسم الشهادة بالإنجليزي',
        'Bachelor of Dental Surgery',
      );
      await tap(tester, find.text('إضافة').last);

      // Sunday, 4:00 pm.
      await tap(tester, find.bySemanticsLabel('يداوم الأحد'));
      await tap(tester, find.text('+ إضافة وقت').first);
      expect(find.text('إضافة وقت · الأحد'), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('٤:٠٠ مساءً'));
      await tap(tester, find.text('إضافة ٤:٠٠ مساءً'));
      expect(find.text('٤:٠٠ مساءً'), findsOneWidget);

      await tap(tester, find.text('حفظ'));
      expect(find.byType(DoctorsPage), findsOneWidget);
      expect(find.text('انحفظ ملف د. يوسف الكندري'), findsOneWidget);
      expect(
        sl<ScheduleCubit>().state.doctors.map((d) => d.name.ar),
        contains('يوسف الكندري'),
      );
    });

    testWidgets('a booked start can be neither deleted nor changed', (
      tester,
    ) async {
      await start(tester);
      await tap(tester, find.text('تعديل'));
      expect(find.text('تعديل: د. فهد الرشيدي'), findsOneWidget);
      // Monday 7 December, 4:30 pm, is booked.
      await reveal(tester, find.bySemanticsLabel('يداوم السبت'));
      final monday = find.ancestor(
        of: find.text('الاثنين'),
        matching: find.byType(Column),
      );
      final booked = find
          .descendant(of: monday.first, matching: find.text('٤:٣٠ مساءً'))
          .first;
      await tap(tester, booked);
      expect(
        find.text('هالوقت عليه موعد. ألغِ الموعد مع السبب أول.'),
        findsOneWidget,
      );
      expect(find.text('تعديل وقت · الاثنين'), findsNothing);
    });

    testWidgets('deleting Dr Fahad: cancel his bookings with a reason first', (
      tester,
    ) async {
      await start(tester);
      final before = sl<TodayCubit>().state.appointments.length;
      await tap(tester, find.text('حذف').first);
      expect(find.text('حذف د. فهد الرشيدي'), findsOneWidget);
      expect(find.textContaining('يشتغل «حذف الطبيب»'), findsOneWidget);
      expect(find.text('حصة الدوسري'), findsOneWidget);
      await tap(tester, find.textContaining('إلغاء كل المواعيد'));
      expect(
        find.text('اكتب سبب الإلغاء. يوصل لكل مريض مع إشعار الإلغاء.'),
        findsOneWidget,
      );
      await type(tester, 'سبب الإلغاء', 'الطبيب ما عاد يداوم في الفرع.');
      await tap(tester, find.textContaining('إلغاء كل المواعيد'));
      expect(find.text('ما عنده مواعيد قادمة.'), findsOneWidget);
      await tap(tester, find.text('حذف الطبيب'));
      expect(find.text('انحذف د. فهد الرشيدي'), findsOneWidget);
      expect(find.text('د. فهد الرشيدي'), findsNothing);
      // Today drops his cancelled bookings from the open list.
      expect(
        sl<TodayCubit>().state.appointments.length,
        lessThanOrEqualTo(before),
      );
    });
  });

  testLayouts('Specialities & doctors fit', (tester, layout) async {
    await start(tester, layout: layout);
    expect(tester.takeException(), isNull);
    final ar = layout.locale.languageCode == 'ar';
    await tap(tester, find.text(ar ? 'تعديل' : 'Edit').first);
    expect(find.byType(DoctorFormPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tap(tester, find.text(ar ? 'حفظ' : 'Save'));
    expect(tester.takeException(), isNull);
  });
}
