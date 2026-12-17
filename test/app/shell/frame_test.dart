import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/emergency/presentation/pages/emergency_page.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/shell_fakes.dart';

/// The frame on the mock clinic (phase 3): header, tabs, branch picker,
/// status bar, notifications and the first-login alerts sheet.
void main() {
  setUpAll(initLocalizationForTests);
  tearDown(sl.reset);

  Future<void> start(
    WidgetTester tester, {
    LayoutCase? layout,
    PushPermission permission = PushPermission.granted,
  }) async {
    registerShellFakes(permission: permission);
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
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  const hawalli = 'عيادة النور للأسنان – حولي';

  group('header and tabs', () {
    testLayouts('every tab shows the header and fits', (tester, layout) async {
      await start(tester, layout: layout);
      final ar = layout.locale.languageCode == 'ar';
      expect(
        find.text(ar ? hawalli : 'Alnoor Dental Clinic – Hawalli'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the date, the bell and the tab counts follow the branch', (
      tester,
    ) async {
      await start(tester);
      expect(find.text('الأحد ٦ ديسمبر'), findsOneWidget);
      // Hawalli: five unread notifications, two appointments to mark and
      // two new emergencies (tab counts from Today's data, R63).
      expect(
        find.descendant(of: find.byType(AppHeader), matching: find.text('٥')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(AppTabBar), matching: find.text('٢')),
        findsNWidgets(2),
      );
    });

    testWidgets('the header stays on every tab', (tester) async {
      await start(tester);
      for (final tab in ['الجدول', 'الطوارئ', 'المزيد']) {
        await tapText(tester, tab);
        expect(find.text(hawalli), findsOneWidget);
      }
    });
  });

  group('branch picker', () {
    testWidgets('lists every branch with its state, deleted last', (
      tester,
    ) async {
      await start(tester);
      await tapText(tester, hawalli);

      expect(find.text('الفرع'), findsOneWidget);
      expect(find.text('منشور، ٥ إشعار جديد'), findsOneWidget);
      expect(find.text('عند الإدارة للمراجعة، ما يطلع للمرضى'), findsOneWidget);
      expect(find.text('محذوف · باقي ٤٤٢ يوم للاسترجاع'), findsOneWidget);
      expect(find.text('إضافة فرع جديد'), findsOneWidget);
      final deleted = tester.getTopLeft(
        find.text('عيادة النور للأسنان – الفروانية'),
      );
      final frozen = tester.getTopLeft(
        find.text('عيادة النور للأسنان – الجهراء'),
      );
      expect(deleted.dy, greaterThan(frozen.dy));
    });

    testWidgets('switching keeps the tab and says so', (tester) async {
      await start(tester);
      await tapText(tester, 'الجدول');
      await tapText(tester, hawalli);
      await tapText(tester, 'عيادة النور للأسنان – السالمية');

      expect(
        find.text('صرت على عيادة النور للأسنان – السالمية'),
        findsOneWidget,
      );
      // Still on Schedule, which says why it is off for this branch.
      expect(find.text('الجدول يتفعل بعد نشر الفرع'), findsOneWidget);
      // Salmiya has nothing unread and nothing to mark.
      expect(
        find.descendant(of: find.byType(AppTabBar), matching: find.text('٢')),
        findsNothing,
      );
      expect(
        find.descendant(of: find.byType(AppHeader), matching: find.text('٥')),
        findsNothing,
      );
    });

    testWidgets('"Add a new branch" opens its page in the tab', (tester) async {
      await start(tester);
      await tapText(tester, hawalli);
      await tapText(tester, 'إضافة فرع جديد');
      expect(find.text('فرع جديد'), findsOneWidget);
      expect(find.text('اليوم'), findsWidgets);
    });
  });

  group('status bar on Today', () {
    Future<void> pick(WidgetTester tester, String branch) async {
      await tapText(tester, hawalli);
      await tapText(tester, 'عيادة النور للأسنان – $branch');
      // Let the switch toast go.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    testWidgets('saved changes publish', (tester) async {
      await start(tester);
      expect(find.text('عندك تعديلات محفوظة ما انتشرت'), findsOneWidget);
      await tapText(tester, 'حدّث وانشر');
      expect(find.text('انتشر الفرع، والتعديلات طلعت للمرضى.'), findsOneWidget);
      expect(find.text('عندك تعديلات محفوظة ما انتشرت'), findsNothing);
    });

    testWidgets('a frozen branch asks to unfreeze, then cancels', (
      tester,
    ) async {
      await start(tester);
      await pick(tester, 'الجهراء');
      expect(find.text('الفرع مجمّد'), findsOneWidget);

      await tapText(tester, 'طلب فك التجميد');
      expect(find.text('انرسل طلب فك التجميد للإدارة'), findsOneWidget);
      expect(find.text('طلب فك التجميد قيد المراجعة'), findsOneWidget);

      await tapText(tester, 'إلغاء الطلب');
      expect(find.text('انلغى طلب فك التجميد'), findsOneWidget);
      expect(find.text('الفرع مجمّد'), findsOneWidget);
    });

    testWidgets('a deleted branch asks to restore in place', (tester) async {
      await start(tester);
      await pick(tester, 'الفروانية');
      expect(find.text('الفرع محذوف'), findsOneWidget);

      await tapText(tester, 'طلب استرجاع');
      expect(find.text('انرسل طلب الاسترجاع للإدارة'), findsOneWidget);
      expect(
        find.text('طلب الاسترجاع قيد المراجعة. نبلغكم أول ما ترد الإدارة.'),
        findsOneWidget,
      );
    });

    testWidgets('«ملف العيادة» opens the clinic profile', (tester) async {
      await start(tester);
      await pick(tester, 'السالمية');
      await tapText(tester, 'ملف العيادة');
      expect(find.text('بيانات العيادة'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('رجوع').first);
      await tester.pumpAndSettle();
      expect(find.text('الفرع عند الإدارة للمراجعة'), findsOneWidget);
    });
  });

  group('notifications', () {
    Future<void> openBell(WidgetTester tester) async {
      await tester.tap(find.bySemanticsLabel(RegExp('الإشعارات')).first);
      await tester.pumpAndSettle();
    }

    testWidgets('appointments first, read on tap', (tester) async {
      await start(tester);
      await openBell(tester);

      expect(
        find.text('الحجوزات الجديدة من برنامج المرضى، لهذا الفرع فقط.'),
        findsOneWidget,
      );
      expect(find.text('لولوة المطيري'), findsOneWidget);
      expect(
        find.textContaining('صاحب الحساب: عبدالله المطيري (الأب)'),
        findsOneWidget,
      );
      expect(find.text('د. فهد الرشيدي، تقويم الأسنان'), findsOneWidget);
      expect(find.text('قبل ١٢ دقيقة'), findsOneWidget);

      await tapText(tester, 'لولوة المطيري');
      await tester.tap(find.bySemanticsLabel('رجوع').first);
      await tester.pumpAndSettle();
      expect(find.text('٤'), findsOneWidget);
    });

    testWidgets('"Other" groups today and the admin', (tester) async {
      await start(tester);
      await openBell(tester);
      await tapText(tester, 'أخرى');

      expect(find.text('من الإدارة'), findsOneWidget);
      expect(find.text('طلب طوارئ جديد #٣١٢'), findsOneWidget);
      expect(find.text('خالد العنزي متوجّه للفرع الحين.'), findsOneWidget);
      expect(find.text('من ١١ إلى ١٧ ديسمبر.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an emergency opens the Emergency tab', (tester) async {
      await start(tester);
      await openBell(tester);
      await tapText(tester, 'أخرى');
      await tapText(tester, 'طلب طوارئ جديد #٣١٢');
      expect(find.byType(EmergencyPage), findsOneWidget);
    });

    testLayouts('the page fits', (tester, layout) async {
      await start(tester, layout: layout);
      await tester.tap(
        find.bySemanticsLabel(RegExp('الإشعارات|Notifications')).first,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('first-login alerts sheet', () {
    testWidgets('"Continue" turns alerts on', (tester) async {
      await start(tester, permission: PushPermission.notAsked);
      expect(find.text('خلّ التنبيهات توصلك'), findsOneWidget);
      await tapText(tester, 'متابعة');
      expect(find.text('التنبيهات شغالة'), findsOneWidget);
    });

    testWidgets('"Not now" leaves a way back on the notifications page', (
      tester,
    ) async {
      await start(tester, permission: PushPermission.notAsked);
      await tapText(tester, 'مو الحين');
      await tester.tap(find.bySemanticsLabel(RegExp('الإشعارات')).first);
      await tester.pumpAndSettle();

      expect(find.text('إشعارات الجهاز مقفلة'), findsOneWidget);
      await tapText(tester, 'افتح إعدادات الجهاز');
      expect(
        find.text('التنبيهات صارت شغالة من إعدادات الجهاز'),
        findsOneWidget,
      );
      expect(find.text('إشعارات الجهاز مقفلة'), findsNothing);
    });
  });
}
