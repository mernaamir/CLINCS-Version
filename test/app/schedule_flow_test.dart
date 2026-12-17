import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/pages/phone_booking_page.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/pages/schedule_page.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// Schedule on the mock clinic (phase 5), Sunday 6 December at 2:20 pm.
/// Hawalli: Dr Fahad (two specialities, off on Friday, Tuesday full),
/// Dr Sara and Dr Noura (on leave on Wednesday). 6:30 pm today is booked
/// from another device the moment the clinic saves it.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Pages build lazily: scroll to what is below.
    if (finder.evaluate().isEmpty) {
      final form = find.byType(PhoneBookingPage);
      final page = form.evaluate().isEmpty ? find.byType(SchedulePage) : form;
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(of: page, matching: find.byType(Scrollable))
            .first,
      );
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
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
        child: App(session: signedInSession()),
      ),
    );
    await tester.pumpUntilLocalized();
    await tester.pumpAndSettle();
    final ar = l.locale.languageCode == 'ar';
    await tap(
      tester,
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(ar ? 'الجدول' : 'Schedule'),
      ),
    );
  }

  Finder inToast(String text) =>
      find.descendant(of: find.byType(SnackBar), matching: find.text(text));

  Future<void> pick(WidgetTester tester, String select, String option) async {
    await tap(
      tester,
      find.descendant(
        of: find.byType(PhoneBookingPage),
        matching: find.text(select),
      ),
    );
    await tap(tester, find.text(option).last);
  }

  Future<void> fillForm(
    WidgetTester tester, {
    String day = 'اليوم',
    bool monthAndYear = true,
  }) async {
    await tap(tester, find.text('تقويم الأسنان'));
    await tester.enterText(
      find.widgetWithText(TextField, 'مثلاً: فاطمة أحمد'),
      'مريم الكندري',
    );
    await pick(tester, day, '١٢');
    if (monthAndYear) {
      await pick(tester, 'الشهر', 'أبريل');
      await pick(tester, 'السنة', '٢٠٢٠');
    }
    final civilId = find.byType(TextField).at(1);
    await tester.ensureVisible(civilId);
    await tester.enterText(civilId, '٠١٢٣٤٥٦٧٨٩٠١');
    await tester.ensureVisible(find.byType(TextField).last);
    await tester.enterText(find.byType(TextField).last, '50001234');
    await tester.pumpAndSettle();
  }

  testWidgets('the strip, the first doctor and today\'s starts', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('د. فهد الرشيدي'), findsOneWidget);
    expect(find.text('تقويم الأسنان، طب الأسنان التجميلي'), findsOneWidget);
    expect(find.text('مليان'), findsOneWidget);
    expect(find.text('١١ وقت، ٧ متاح'), findsOneWidget);
    expect(find.text('عبدالرحمن الشمري'), findsOneWidget);
    expect(find.text('مسكّر'), findsWidgets);
    expect(find.text('متاح، اضغطه للحجز بالتلفون'), findsOneWidget);
  });

  testWidgets('a full day says every start is booked', (tester) async {
    await start(tester);
    await tap(tester, find.text('مليان'));
    expect(find.text('كل الأوقات محجوزة'), findsOneWidget);
  });

  testWidgets('the doctor picker searches in either language (R67)', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('تغيير'));
    expect(find.text('اختار الطبيب'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('ما في طبيب بهالاسم'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'noura');
    await tester.pumpAndSettle();
    await tap(tester, find.text('د. نورة الشمري').last);
    expect(find.text('اختار الطبيب'), findsNothing);
    expect(find.text('د. نورة الشمري'), findsOneWidget);

    // Wednesday: on leave.
    await tap(tester, find.text('الأربعاء').first);
    expect(find.text('الطبيب في إجازة بهاليوم'), findsOneWidget);
    expect(find.text('اختار يوم ثاني أو طبيب ثاني.'), findsOneWidget);
  });

  testWidgets('an off day, and a date from the calendar (R66)', (tester) async {
    await start(tester);
    await tap(tester, find.text('الجمعة').first);
    expect(find.text('الطبيب ما يداوم بهاليوم'), findsOneWidget);

    await tap(tester, find.text('تاريخ ثاني'));
    expect(find.text('اختار التاريخ'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('الشهر اللي بعد'));
    await tap(tester, find.text('١٤').last);
    expect(find.text('اختار التاريخ'), findsNothing);
    expect(find.textContaining('١٤ يناير'), findsWidgets);
  });

  testWidgets('a free start: errors, then booked by phone (R69)', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('٧:٠٠'));
    expect(find.byType(PhoneBookingPage), findsOneWidget);
    expect(find.text('حجز بالتلفون'), findsOneWidget);

    await tap(tester, find.text('احجز الوقت'));
    expect(find.text('هالخانة مطلوبة'), findsNWidgets(5));

    final civilId = find.byType(TextField).at(1);
    await tester.ensureVisible(civilId);
    await tester.enterText(civilId, '0123');
    await tester.ensureVisible(find.byType(TextField).last);
    await tester.enterText(find.byType(TextField).last, '5000');
    await pick(tester, 'اليوم', '٣١');
    await pick(tester, 'الشهر', 'أبريل');
    await pick(tester, 'السنة', '٢٠٢٠');
    await tap(tester, find.text('احجز الوقت'));
    expect(find.text('التاريخ غلط. تأكد من اليوم والشهر.'), findsOneWidget);
    expect(find.text('الرقم لازم ٨ أرقام'), findsOneWidget);
    expect(find.text('الرقم المدني لازم ١٢ رقم'), findsOneWidget);

    await fillForm(tester, day: '٣١', monthAndYear: false);
    await tap(tester, find.text('احجز الوقت'));
    expect(find.byType(PhoneBookingPage), findsNothing);
    expect(inToast('انحجز ٧:٠٠ مساءً لـ مريم الكندري'), findsOneWidget);
    expect(find.text('مريم الكندري'), findsOneWidget);
    expect(find.text('١١ وقت، ٦ متاح'), findsOneWidget);

    // Today lists the new booking.
    await tap(
      tester,
      find.descendant(of: find.byType(AppTabBar), matching: find.text('اليوم')),
    );
    expect(find.text('مريم الكندري'), findsOneWidget);
  });

  testWidgets('a start taken first keeps the caller for another start', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('٦:٣٠'));
    await fillForm(tester);
    await tap(tester, find.text('احجز الوقت'));
    expect(find.text('هالوقت انحجز قبل شوي'), findsOneWidget);

    await tap(tester, find.text('اختار وقت ثاني'));
    expect(find.byType(PhoneBookingPage), findsNothing);
    expect(find.text('١١ وقت، ٦ متاح'), findsOneWidget);

    await tap(tester, find.text('٧:٣٠'));
    expect(find.text('مريم الكندري'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).at(1)).controller?.text,
      '٠١٢٣٤٥٦٧٨٩٠١',
    );
    expect(find.text('٥٠٠٠١٢٣٤'), findsNothing);
    await tap(tester, find.text('احجز الوقت'));
    expect(inToast('انحجز ٧:٣٠ مساءً لـ مريم الكندري'), findsOneWidget);
  });

  testWidgets('close a start without a booking, then open it', (tester) async {
    await start(tester);
    await tap(tester, find.text('٨:٠٠'));
    await tap(tester, find.text('تسكير الوقت بدون حجز'));
    expect(inToast('انسكّر ٨:٠٠ مساءً بدون حجز'), findsOneWidget);
    expect(find.text('١١ وقت، ٦ متاح'), findsOneWidget);

    await tap(tester, find.text('٨:٠٠'));
    expect(find.text('وقت مسكّر'), findsOneWidget);
    await tap(tester, find.text('فتح الوقت'));
    expect(inToast('انفتح الوقت ورجع متاح'), findsOneWidget);
    expect(find.text('١١ وقت، ٧ متاح'), findsOneWidget);
  });

  testWidgets('a booked start opens its appointment', (tester) async {
    await start(tester);
    await tap(tester, find.text('عبدالرحمن الشمري'));
    expect(find.textContaining('موعد #'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('branches not taking bookings say why', (tester) async {
    await start(tester);
    await tap(tester, find.text('عيادة النور للأسنان – حولي'));
    await tap(tester, find.text('عيادة النور للأسنان – الجهراء'));
    expect(find.text('الحجز الجديد موقوف'), findsOneWidget);
    expect(find.text('الطبيب'), findsNothing);

    await tap(tester, find.text('عيادة النور للأسنان – الجهراء'));
    await tap(tester, find.text('عيادة النور للأسنان – السالمية'));
    expect(find.text('الجدول يتفعل بعد نشر الفرع'), findsOneWidget);
    expect(find.text('عند الإدارة للمراجعة.'), findsOneWidget);

    final branches = sl<BranchCubit>();
    branches.select('ahmadi');
    await tester.pumpAndSettle();
    expect(find.text('فرع جديد، ما انرسل للمراجعة.'), findsOneWidget);

    branches.select('farwaniya');
    await tester.pumpAndSettle();
    expect(find.text('الفرع محذوف'), findsOneWidget);
  });

  testLayouts('Schedule and the phone form fit', (tester, layout) async {
    await start(tester, layout: layout);
    expect(tester.takeException(), isNull);
    final ar = layout.locale.languageCode == 'ar';
    await tap(tester, find.text(ar ? '٧:٠٠' : '7:00'));
    expect(find.byType(PhoneBookingPage), findsOneWidget);
    await tap(tester, find.text(ar ? 'احجز الوقت' : 'Book the time'));
    expect(tester.takeException(), isNull);
  });
}
