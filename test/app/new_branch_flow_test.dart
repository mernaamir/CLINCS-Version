import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/pages/doctor_form_page.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/pages/doctors_page.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/pages/times_page.dart';
import 'package:urclinic_clinic_app/features/new_branch/presentation/pages/new_branch_page.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// «فرع جديد» (phase 10, R37) on the mock clinic, Sunday 6 December 2026.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  const hawalli = 'عيادة النور للأسنان – حولي';

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isNotEmpty) return;
    final page = [DoctorFormPage, DoctorsPage, TimesPage, NewBranchPage]
        .map(find.byType)
        .firstWhere((candidate) => candidate.evaluate().isNotEmpty);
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

  /// Opens a select by its placeholder and picks the row.
  Future<void> select(WidgetTester tester, String label, String option) async {
    await tap(tester, find.text(label).last);
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester) async {
    await type(tester, 'اسم الفرع بالعربي', 'صباح السالم');
    await type(tester, 'اسم الفرع بالإنجليزي', 'Sabah Al-Salem');
    await select(tester, 'المحافظة', 'حولي');
    await select(tester, 'المنطقة', 'السالمية');
    await type(tester, 'العنوان بالعربي', 'قطعة ٣، شارع ٥');
    await type(tester, 'العنوان بالإنجليزي', 'Block 3, Street 5');
    await type(tester, 'رقم تلفون الفرع', '22001100');
    await type(
      tester,
      'رابط خرائط جوجل',
      'https://maps.google.com/?q=Sabah+Al-Salem',
    );
  }

  Future<void> start(
    WidgetTester tester, {
    LayoutCase? layout,
    bool open = true,
  }) async {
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
    if (!open) return;
    final ar = l.locale.languageCode == 'ar';
    await tester.tap(
      find.text(ar ? hawalli : 'Alnoor Dental Clinic – Hawalli'),
    );
    await tester.pumpAndSettle();
    // At 130% the row sits below the sheet's fold.
    final add = find.text(ar ? 'إضافة فرع جديد' : 'Add a new branch');
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
  }

  /// What the next two steps leave in the store: a speciality, a doctor
  /// in it, and one start in the doctor's week.
  Future<void> complete(WidgetTester tester, String branchId) async {
    await tester.runAsync(() async {
      final catalogue = sl<CatalogueRepository>();
      final speciality =
          (await catalogue.addSpeciality(
                    branchId,
                    const LocalizedName(ar: 'أسنان', en: 'Dentistry'),
                  )
                  as Ok<Speciality>)
              .value;
      await catalogue.saveDoctor(
        branchId,
        DoctorProfile(
          id: '',
          name: const LocalizedName(ar: 'سالم', en: 'Salem'),
          gender: Gender.male,
          title: const LocalizedName(ar: 'أخصائي', en: 'Specialist'),
          bio: const LocalizedName(ar: 'نبذة', en: 'Bio'),
          memberships: [Membership(specialityId: speciality.id)],
          week: [
            const WeekDay(working: true, starts: [960]),
            ...emptyWeek.skip(1),
          ],
        ),
      );
    });
  }

  testWidgets('opens empty: the steps wait and sending is locked', (
    tester,
  ) async {
    await start(tester);
    expect(find.byType(NewBranchPage), findsOneWidget);
    expect(find.textContaining('صفحة فاضية للفرع'), findsOneWidget);
    expect(find.text('عبّها تحت واحفظها'), findsOneWidget);
    expect(find.text('تتفعل بعد حفظ البيانات'), findsOneWidget);
    expect(find.text('تتفعل بعد إضافة الأطباء'), findsOneWidget);
    expect(find.text('يشتغل بعد ما تكمّل الخطوات الثلاث.'), findsOneWidget);
    // Before the branch exists the header names the clinic only.
    expect(find.text('عيادة النور للأسنان'), findsOneWidget);
    expect(find.text(hawalli), findsNothing);
    final send = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'إرسال للمراجعة'),
    );
    expect(send.disabledReason, isNotNull);
  });

  testWidgets('saving an empty form marks the fields and makes no branch', (
    tester,
  ) async {
    await start(tester);
    final before = sl<BranchCubit>().state.branches.length;
    await tap(tester, find.text('حفظ الفرع'));
    expect(find.text('ما ينحفظ: في خانات ناقصة أو غلط.'), findsOneWidget);
    expect(sl<BranchCubit>().state.branches, hasLength(before));
  });

  testWidgets('the details save a draft branch and open the next step', (
    tester,
  ) async {
    await start(tester);
    final before = sl<BranchCubit>().state.branches.length;
    await fill(tester);
    await tap(tester, find.text('حفظ الفرع'));

    final cubit = sl<BranchCubit>();
    expect(cubit.state.branches, hasLength(before + 1));
    final branch = cubit.state.selected!;
    expect(branch.lifecycle, BranchLifecycle.draft);
    expect(branch.name.ar, 'صباح السالم');
    // The form is gone and the steps moved on.
    expect(find.text('حفظ الفرع'), findsNothing);
    expect(find.text('محفوظة: صباح السالم'), findsOneWidget);
    expect(find.text('أضيفوا تخصص وطبيب'), findsOneWidget);
    expect(find.text('عيادة النور للأسنان – صباح السالم'), findsOneWidget);
    expect(find.text('تعديل'), findsOneWidget);
    expect(find.text('كمّل'), findsOneWidget);
  });

  testWidgets('a draft branch continues where it stopped', (tester) async {
    await start(tester, open: false);
    final cubit = sl<BranchCubit>();
    await tester.runAsync(cubit.load);
    cubit.select('ahmadi');
    await tester.pumpAndSettle();
    await tester.tap(find.text('كمّل').first);
    await tester.pumpAndSettle();
    expect(find.byType(NewBranchPage), findsOneWidget);
    // «الأحمدي» has no data saved yet, so the form shows with its own name.
    expect(find.text('عبّها تحت واحفظها'), findsOneWidget);
    await reveal(tester, find.text('حفظ الفرع'));
    expect(find.text('حفظ الفرع'), findsOneWidget);
  });

  testWidgets('adding a doctor returns to the same draft and opens times', (
    tester,
  ) async {
    await start(tester);
    await fill(tester);
    await tap(tester, find.text('حفظ الفرع'));
    final branches = sl<BranchCubit>();
    final draft = branches.state.selectedId;
    final readyToSend = find.widgetWithText(AppButton, 'إرسال للمراجعة');

    await tap(tester, find.text('كمّل'));
    expect(find.byType(DoctorsPage), findsOneWidget);
    await tap(tester, find.text('+ إضافة تخصص'));
    await type(tester, 'الاسم بالعربي', 'أسنان');
    await type(tester, 'الاسم بالإنجليزي', 'Dentistry');
    await tap(tester, find.text('إضافة'));
    await tap(tester, find.text('+ إضافة طبيب هني'));
    await tap(tester, find.text('طبيب جديد'));
    expect(find.byType(DoctorFormPage), findsOneWidget);
    await type(tester, 'الاسم الكامل (عربي)', 'سالم');
    await type(tester, 'الاسم بالإنجليزي', 'Salem');
    await type(tester, 'المسمى (عربي)', 'أخصائي');
    await type(tester, 'المسمى (إنجليزي)', 'Specialist');
    await tap(tester, find.text('ذكر'));
    await type(tester, 'بالعربي', 'أخصائي أسنان');
    await type(tester, 'بالإنجليزي', 'Dentistry specialist');
    await tap(tester, find.text('حفظ'));

    expect(find.byType(NewBranchPage), findsOneWidget);
    expect(find.text('محفوظة: صباح السالم'), findsOneWidget);
    expect(find.text('تخصص واحد، طبيب واحد'), findsOneWidget);
    expect(find.text('حددوا أوقات كل طبيب'), findsOneWidget);
    expect(branches.state.selectedId, draft);
    expect(tester.widget<AppButton>(readyToSend).disabledReason, isNotNull);

    await tap(tester, find.text('كمّل'));
    expect(find.byType(TimesPage), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('يداوم الأحد'));
    await tap(tester, find.text('+ إضافة وقت').first);
    await tap(tester, find.bySemanticsLabel('٤:٠٠ مساءً'));
    await tap(tester, find.text('إضافة ٤:٠٠ مساءً'));
    await tap(tester, find.bySemanticsLabel('رجوع'));

    expect(find.byType(NewBranchPage), findsOneWidget);
    expect(find.text('لكل طبيب أوقاته'), findsOneWidget);
    expect(tester.widget<AppButton>(readyToSend).disabledReason, isNull);
    await tap(tester, readyToSend);
    expect(branches.state.selected!.lifecycle, BranchLifecycle.review);
    expect(branches.state.selectedId, draft);
  });

  testWidgets('a speciality alone leaves the times locked', (tester) async {
    await start(tester);
    await fill(tester);
    await tap(tester, find.text('حفظ الفرع'));
    await tester.runAsync(
      () => sl<CatalogueRepository>().addSpeciality(
        sl<BranchCubit>().state.selectedId!,
        const LocalizedName(ar: 'أسنان', en: 'Dentistry'),
      ),
    );
    // Back, then «كمّل» on the bar: the page reads the branch again.
    await tester.tap(find.bySemanticsLabel(RegExp(r'^(رجوع|Back)$')).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('كمّل').first);
    await tester.pumpAndSettle();
    expect(find.text('أضيفوا تخصص وطبيب'), findsOneWidget);
    expect(find.text('تتفعل بعد إضافة الأطباء'), findsOneWidget);
    final send = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'إرسال للمراجعة'),
    );
    expect(send.disabledReason, isNotNull);
  });

  testWidgets('with every step done the branch goes for review', (
    tester,
  ) async {
    await start(tester);
    await fill(tester);
    await tap(tester, find.text('حفظ الفرع'));
    await complete(tester, sl<BranchCubit>().state.selectedId!);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^(رجوع|Back)$')).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('كمّل').first);
    await tester.pumpAndSettle();

    expect(find.text('تخصص واحد، طبيب واحد'), findsOneWidget);
    expect(find.text('لكل طبيب أوقاته'), findsOneWidget);
    expect(
      find.text(
        'بعد الإرسال يطلع «بانتظار موافقة الإدارة». الفرع ما ينشر إلا بعد الموافقة.',
      ),
      findsOneWidget,
    );
    final id = sl<BranchCubit>().state.selectedId!;
    await tap(tester, find.text('إرسال للمراجعة'));
    // The review is not about the opening hours: they come after (R53).
    expect(
      sl<BranchCubit>().state.branches.singleWhere((b) => b.id == id).lifecycle,
      BranchLifecycle.review,
    );
    expect(find.byType(NewBranchPage), findsNothing);
  });

  testLayouts('the new branch page fits', (tester, layout) async {
    await start(tester, layout: layout);
    expect(tester.takeException(), isNull);
    final ar = layout.locale.languageCode == 'ar';
    await tap(tester, find.text(ar ? 'حفظ الفرع' : 'Save branch'));
    expect(tester.takeException(), isNull);
  });
}
