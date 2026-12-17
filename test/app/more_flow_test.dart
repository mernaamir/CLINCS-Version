import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/month_calendar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/pages/all_appointments_page.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/pages/sign_in_page.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/pages/patients_page.dart';
import 'package:urclinic_clinic_app/features/today/presentation/pages/attendance_page.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// «المزيد» and the pages it opens (phase 7), on the mock clinic at 2:20 pm
/// on Sunday 6 December. Hawalli has 21 patients, eight bookings today
/// (three doctors), two closed times and one cancelled booking.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(() {
    registerShellFakes();
    // Log out lands on sign-in, which builds its own cubit.
    sl.registerFactory(() => SignInCubit(sl()));
  });
  tearDown(sl.reset);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Scroll only when needed: the header on top must stay in view.
    if (finder.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
    }
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder tab(String label) =>
      find.descendant(of: find.byType(AppTabBar), matching: find.text(label));

  late MockAuthRepository auth;

  Future<void> start(WidgetTester tester, {LayoutCase? layout}) async {
    auth = MockAuthRepository();
    sl.registerSingleton<AuthRepository>(auth);
    when(auth.signOut).thenAnswer((_) async => const Ok(null));
    final l =
        layout ??
        (locale: AppLocales.arabic, size: defaultViewport, textScale: 1.0);
    tester.setLayout(size: l.size, textScale: l.textScale);
    await tester.pumpWidget(
      localizedTestRoot(
        locale: l.locale,
        child: App(session: SessionCubit(auth)..signedIn(approvedAccount)),
      ),
    );
    await tester.pumpUntilLocalized();
    await tester.pumpAndSettle();
    final ar = l.locale.languageCode == 'ar';
    await tap(tester, tab(ar ? 'المزيد' : 'More'));
  }

  Finder inPage<T extends Widget>(String text) =>
      find.descendant(of: find.byType(T), matching: find.text(text));

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel(RegExp('^(رجوع|Back)\$')).last);
    await tester.pumpAndSettle();
  }

  group('More', () {
    testWidgets('lists the pages, the language and log out', (tester) async {
      await start(tester);
      expect(find.text('الصفحات اللي ما تنفتح كل يوم.'), findsOneWidget);
      for (final title in [
        'الحضور',
        'المرضى',
        'كل المواعيد',
        'التخصصات والأطباء',
        'أوقات المواعيد',
        'ملف العيادة',
        'العروض',
        'الإعدادات',
      ]) {
        expect(find.text(title), findsOneWidget, reason: title);
      }
      expect(find.text('كل اللي حجزوا في الفرع'), findsOneWidget);
      expect(find.text('اللغة'), findsOneWidget);
      expect(find.text('العربية'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('تسجيل الخروج'), findsOneWidget);
    });

    testWidgets('the badge on «الحضور» counts what needs marking', (
      tester,
    ) async {
      await start(tester);
      expect(find.byType(StatusBadge), findsOneWidget);
    });

    testWidgets('«الحضور» opens inside the tab', (tester) async {
      await start(tester);
      await tap(tester, find.text('الحضور'));
      expect(find.byType(AttendancePage), findsOneWidget);
      expect(tab('المزيد'), findsOneWidget);
      await back(tester);
      expect(find.text('تسجيل الخروج'), findsOneWidget);
    });

    testWidgets('the pages of phase 8 show their title and a way back', (
      tester,
    ) async {
      await start(tester);
      await tap(tester, find.text('التخصصات والأطباء'));
      expect(find.text('التخصصات والأطباء'), findsOneWidget);
      await back(tester);
      await tap(tester, find.text('أوقات المواعيد'));
      await back(tester);
      await tap(tester, find.text('العروض'));
      await back(tester);
      expect(find.text('تسجيل الخروج'), findsOneWidget);
    });

    testWidgets('«ملف العيادة» and «الإعدادات» open from here', (tester) async {
      await start(tester);
      await tap(tester, find.text('ملف العيادة'));
      await back(tester);
      await tap(tester, find.text('الإعدادات'));
      await back(tester);
      expect(find.text('تسجيل الخروج'), findsOneWidget);
    });

    testWidgets('switches the language and back', (tester) async {
      await start(tester);
      await tap(tester, find.text('English'));
      expect(find.text('Pages you don’t open every day.'), findsOneWidget);
      expect(find.text('Patients'), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);
      await tap(tester, find.text('العربية'));
      expect(find.text('المرضى'), findsOneWidget);
    });

    testWidgets('log out returns to sign-in', (tester) async {
      await start(tester);
      await tap(tester, find.text('تسجيل الخروج'));
      expect(find.byType(SignInPage), findsOneWidget);
    });
  });

  group('Patients', () {
    Future<void> open(WidgetTester tester) async {
      await start(tester);
      await tap(tester, find.text('المرضى'));
      expect(find.byType(PatientsPage), findsOneWidget);
    }

    testWidgets('the list, counted and sorted by name (R58)', (tester) async {
      await open(tester);
      expect(inPage<PatientsPage>('٢١ مريض'), findsOneWidget);
      expect(inPage<PatientsPage>('مرتبين بالاسم'), findsOneWidget);
      expect(find.text('ابحث باسم المريض أو رقم التلفون'), findsOneWidget);
      expect(find.text('أحمد البلوشي'), findsOneWidget);
      expect(find.text('عدد المواعيد: ١'), findsWidgets);
    });

    testWidgets('a dependant shows who they depend on', (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextField), 'نورة');
      await tester.pumpAndSettle();
      expect(find.textContaining('تابعة لـ'), findsOneWidget);
      expect(find.textContaining('سالم العجمي'), findsOneWidget);
    });

    testWidgets('searches by name or number, and clears', (tester) async {
      await open(tester);
      await tester.enterText(find.byType(TextField), 'مريم');
      await tester.pumpAndSettle();
      expect(inPage<PatientsPage>('مريض واحد'), findsOneWidget);
      expect(find.text('عدد المواعيد: ٢'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '٥٠٠٠٢٥٧٤');
      await tester.pumpAndSettle();
      expect(find.text('مريم الصباح'), findsOneWidget);

      await tap(tester, find.byTooltip('مسح البحث'));
      expect(inPage<PatientsPage>('٢١ مريض'), findsOneWidget);
    });

    testWidgets('no match says so, and «مسح البحث» brings the list back', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(find.byType(TextField), 'زززز');
      await tester.pumpAndSettle();
      expect(find.text('ما في مريض بهالاسم أو الرقم'), findsOneWidget);
      expect(
        find.text('تأكد من الكتابة، أو ابحث برقم صاحب الحساب.'),
        findsOneWidget,
      );
      await tap(tester, inPage<PatientsPage>('مسح البحث'));
      expect(inPage<PatientsPage>('٢١ مريض'), findsOneWidget);
    });

    testWidgets('a branch with no bookings has no patients yet', (
      tester,
    ) async {
      await open(tester);
      await back(tester);
      await tap(tester, find.text('عيادة النور للأسنان – حولي'));
      await tap(tester, find.text('عيادة النور للأسنان – السالمية'));
      await tap(tester, find.text('المرضى'));
      expect(find.text('ما في مرضى للحين'), findsOneWidget);
      expect(
        find.text('أول ما يحجز مريض من برنامج المرضى بيطلع هني.'),
        findsOneWidget,
      );
    });
  });

  group('All appointments', () {
    Future<void> open(WidgetTester tester) async {
      await start(tester);
      await tap(tester, find.text('كل المواعيد'));
      expect(find.byType(AllAppointmentsPage), findsOneWidget);
    }

    Finder inAll(String text) => inPage<AllAppointmentsPage>(text);

    testWidgets('opens on today as a table of doctors by times (R12)', (
      tester,
    ) async {
      await open(tester);
      expect(inAll('اليوم'), findsOneWidget);
      expect(find.textContaining('٦ ديسمبر'), findsWidgets);
      expect(inAll('٨ حجوزات · الملغية ما تنحسب'), findsOneWidget);
      expect(inAll('الأوقات المسكّرة (٢)'), findsOneWidget);
      expect(inAll('د. فهد الرشيدي'), findsOneWidget);
      expect(inAll('عبدالرحمن الشمري'), findsOneWidget);
      expect(inAll('محجوز عندنا'), findsWidgets);
      expect(inAll('متاح'), findsWidgets);
    });

    testWidgets('a cancelled booking shows under its freed time', (
      tester,
    ) async {
      await open(tester);
      expect(find.textContaining('· ملغي'), findsOneWidget);
    });

    testWidgets('the arrows move a day', (tester) async {
      await open(tester);
      await tap(tester, find.bySemanticsLabel('اليوم اللي بعد'));
      expect(find.textContaining('٧ ديسمبر'), findsWidgets);
      expect(inAll('اليوم'), findsNothing);
      await tap(tester, find.bySemanticsLabel('اليوم اللي قبل'));
      expect(inAll('اليوم'), findsOneWidget);
    });

    testWidgets('the calendar picks another day', (tester) async {
      await open(tester);
      await tap(tester, find.textContaining('٦ ديسمبر ٢٠٢٦').first);
      expect(find.byType(MonthCalendar), findsOneWidget);
      await tap(
        tester,
        find.descendant(
          of: find.byType(MonthCalendar),
          matching: find.text('٩'),
        ),
      );
      expect(find.textContaining('٩ ديسمبر'), findsWidgets);
    });

    testWidgets('a speciality keeps its doctors; another drops the doctor', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, inAll('كل الأطباء'));
      await tap(tester, find.text('د. سارة العنزي').last);
      expect(inAll('د. فهد الرشيدي'), findsNothing);
      expect(inAll('٣ حجوزات · الملغية ما تنحسب'), findsOneWidget);

      await tap(tester, inAll('كل التخصصات'));
      await tap(tester, find.text('تقويم الأسنان').last);
      // Sara does not have it: the doctor filter clears.
      expect(inAll('كل الأطباء'), findsOneWidget);
      expect(inAll('د. فهد الرشيدي'), findsOneWidget);
      expect(inAll('د. سارة العنزي'), findsNothing);
    });

    testWidgets('closed times: the list, then «فتح الوقت» (R70)', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, inAll('الأوقات المسكّرة (٢)'));
      expect(find.text('د. سارة العنزي'), findsWidgets);
      await tap(tester, find.text('د. سارة العنزي').last);
      expect(find.text('وقت مسكّر'), findsOneWidget);
      await tap(tester, find.text('فتح الوقت'));
      expect(find.text('انفتح الوقت ورجع متاح'), findsOneWidget);
      // Back on the page, one closed time is left.
      await tester.tapAt(const Offset(10, 60));
      await tester.pumpAndSettle();
      expect(inAll('الأوقات المسكّرة (١)'), findsOneWidget);
    });

    testWidgets('from – to: a list by day, cancelled ones struck out', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('من – إلى'));
      expect(inAll('من'), findsOneWidget);
      expect(inAll('إلى'), findsOneWidget);
      expect(find.textContaining('الملغية ما تنحسب'), findsOneWidget);
      expect(find.textContaining('· اليوم'), findsOneWidget);
      expect(find.text('ملغي'), findsWidgets);
    });

    testWidgets('«إلى» before «من» asks to fix the period', (tester) async {
      await open(tester);
      await tap(tester, find.text('من – إلى'));
      await tap(tester, inAll('إلى'));
      await tap(
        tester,
        find.descendant(
          of: find.byType(MonthCalendar),
          matching: find.text('٥'),
        ),
      );
      expect(find.text('لازم يكون بعد «من»'), findsOneWidget);
      expect(find.text('صحّح الفترة عشان تطلع المواعيد'), findsOneWidget);
      expect(
        find.text('تاريخ «إلى» لازم يكون نفس يوم «من» أو بعده.'),
        findsOneWidget,
      );
    });

    testWidgets('a day with no doctors says there is nothing', (tester) async {
      await open(tester);
      await back(tester);
      await tap(tester, find.text('عيادة النور للأسنان – حولي'));
      await tap(tester, find.text('عيادة النور للأسنان – السالمية'));
      await tap(tester, find.text('كل المواعيد'));
      expect(find.text('ما في مواعيد بهاليوم'), findsOneWidget);
    });
  });

  testWidgets('Today\'s cancelled counter opens «كل المواعيد»', (tester) async {
    await start(tester);
    await tap(tester, tab('اليوم'));
    await tap(tester, find.text('ملغية اليوم'));
    expect(find.byType(AllAppointmentsPage), findsOneWidget);
  });

  testLayouts('More, Patients and All appointments fit', (
    tester,
    layout,
  ) async {
    await start(tester, layout: layout);
    expect(tester.takeException(), isNull);
    final ar = layout.locale.languageCode == 'ar';

    await tap(tester, find.text(ar ? 'المرضى' : 'Patients'));
    expect(find.byType(PatientsPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await back(tester);

    await tap(tester, find.text(ar ? 'كل المواعيد' : 'All appointments'));
    expect(find.byType(AllAppointmentsPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tap(tester, find.text(ar ? 'من – إلى' : 'From – to'));
    expect(tester.takeException(), isNull);
  });
}
