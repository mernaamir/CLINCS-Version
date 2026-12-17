import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_switch.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/emergency/presentation/pages/emergency_page.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// Emergency on the mock clinic (phase 6), at 2:20 pm. Hawalli has the
/// service on and published, two new requests (one for a dependant) and
/// one marked arrived; Jahra has it off and no requests.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Scroll only when needed: the status bar on top must stay in view.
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
        child: App(session: signedInSession()),
      ),
    );
    await tester.pumpUntilLocalized();
    await tester.pumpAndSettle();
    final ar = l.locale.languageCode == 'ar';
    await tap(tester, tab(ar ? 'الطوارئ' : 'Emergency'));
  }

  Finder inToast(String text) =>
      find.descendant(of: find.byType(SnackBar), matching: find.text(text));

  Finder inPage(String text) => find.descendant(
    of: find.byType(EmergencyPage),
    matching: find.text(text),
  );

  testWidgets('the switch, then today\'s requests, newest first (R57)', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('طوارئ ٢٤/٧'), findsOneWidget);
    expect(find.text('مفعّلة: تطلع للمرضى'), findsOneWidget);
    expect(find.text('طلبات اليوم'), findsOneWidget);
    expect(find.text('٣ طلب، ٢ جديد'), findsOneWidget);

    final first = tester.getTopLeft(find.text('خالد العنزي'));
    final second = tester.getTopLeft(find.text('جود العازمي'));
    expect(first.dy, lessThan(second.dy));
    expect(find.text('طلب #٣١٢، ٢:١٦ مساءً'), findsOneWidget);
    expect(find.text('تابع لصاحب الحساب: ناصر العازمي (ابنة)'), findsOneWidget);
    expect(inPage('جديد'), findsNWidgets(2));
    expect(inPage('وصل'), findsNWidgets(3));
    expect(find.text('طلبات الأيام اللي قبل في موقع العيادات.'), findsOne);
    expect(tab('٢'), findsNWidgets(2));
  });

  testWidgets('arrived, then «تراجع» in the row (R71)', (tester) async {
    await start(tester);
    await tap(tester, find.widgetWithText(AppButton, 'وصل').first);
    expect(
      inToast('تم تسجيل وصول خالد العنزي، وتحدّثت بطاقته عند المريض'),
      findsOneWidget,
    );
    expect(find.text('٣ طلب، ١ جديد'), findsOneWidget);
    expect(tab('١'), findsOneWidget);

    await tap(tester, find.widgetWithText(AppButton, 'تراجع').first);
    expect(find.text('٣ طلب، ٢ جديد'), findsOneWidget);
    expect(tab('٢'), findsNWidgets(2));
  });

  testWidgets('the toast undoes «ما وصل»', (tester) async {
    await start(tester);
    await tap(tester, find.widgetWithText(AppButton, 'ما وصل').first);
    expect(inToast('تم تسجيل عدم وصول خالد العنزي'), findsOneWidget);
    expect(find.text('٣ طلب، ١ جديد'), findsOneWidget);
    await tester.tap(inToast('تراجع'));
    await tester.pumpAndSettle();
    expect(find.text('٣ طلب، ٢ جديد'), findsOneWidget);
  });

  testWidgets('Today and Emergency mark the same request', (tester) async {
    await start(tester);
    await tap(tester, tab('اليوم'));
    await tap(tester, find.text('وصل').first);
    await tap(tester, tab('الطوارئ'));
    expect(find.text('٣ طلب، ١ جديد'), findsOneWidget);
  });

  testWidgets('turning it off is a draft until «حدّث وانشر»', (tester) async {
    await start(tester);
    await tap(tester, find.byType(AppSwitch));
    expect(find.text('موقوفة، وتختفي عن المرضى بعد النشر'), findsOneWidget);

    await tap(tester, find.text('حدّث وانشر'));
    expect(find.text('موقوفة: ما تطلع للمرضى'), findsOneWidget);
    expect(find.text('حدّث وانشر'), findsNothing);

    await tap(tester, find.byType(AppSwitch));
    expect(find.text('مفعّلة، وتطلع للمرضى بعد النشر'), findsOneWidget);
    expect(find.text('حدّث وانشر'), findsOneWidget);
    // Back to off: nothing left to publish.
    await tap(tester, find.byType(AppSwitch));
    expect(find.text('موقوفة: ما تطلع للمرضى'), findsOneWidget);
    expect(find.text('حدّث وانشر'), findsNothing);
  });

  testWidgets('off and no requests says why (canvas EmergencyOff)', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('عيادة النور للأسنان – حولي'));
    await tap(tester, find.text('عيادة النور للأسنان – الجهراء'));
    expect(find.text('موقوفة: ما تطلع للمرضى'), findsOneWidget);
    expect(find.text('ما في طلبات طوارئ اليوم'), findsOneWidget);
    expect(
      find.text(
        'الخدمة موقوفة، فالمرضى ما يقدرون يرسلون طلبات لهذا الفرع. '
        'شغّلها وانشر عشان تطلع لهم.',
      ),
      findsOneWidget,
    );
  });

  testLayouts('Emergency fits', (tester, layout) async {
    await start(tester, layout: layout);
    expect(tester.takeException(), isNull);
    final ar = layout.locale.languageCode == 'ar';
    await tap(
      tester,
      find.widgetWithText(AppButton, ar ? 'ما وصل' : 'Did not arrive').first,
    );
    expect(tester.takeException(), isNull);
  });
}
