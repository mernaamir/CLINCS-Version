import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/emergency/presentation/pages/emergency_page.dart';
import 'package:urclinic_clinic_app/features/today/presentation/pages/today_page.dart';

import '../../helpers/auth_fakes.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/shell_fakes.dart';

void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  Future<void> pumpShell(WidgetTester tester, LayoutCase layout) async {
    tester.setLayout(size: layout.size, textScale: layout.textScale);
    await tester.pumpWidget(
      localizedTestRoot(
        locale: layout.locale,
        child: App(session: signedInSession()),
      ),
    );
    await tester.pumpUntilLocalized();
    await tester.pumpAndSettle();
  }

  const labels = {
    'ar': ['اليوم', 'الجدول', 'الطوارئ', 'المزيد'],
    'en': ['Today', 'Schedule', 'Emergency', 'More'],
  };

  testLayouts('four fixed tabs, Today first (R63, R72)', (
    tester,
    layout,
  ) async {
    await pumpShell(tester, layout);

    final names = labels[layout.locale.languageCode]!;
    final bar = find.byType(AppTabBar);
    for (final name in names) {
      expect(
        find.descendant(of: bar, matching: find.text(name)),
        findsOneWidget,
      );
    }
    // Today opens first: its appointments show.
    expect(find.byType(TodayPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testLayouts('tapping a tab opens it', (tester, layout) async {
    await pumpShell(tester, layout);

    final names = labels[layout.locale.languageCode]!;
    await tester.tap(find.text(names[2]));
    await tester.pumpAndSettle();

    expect(find.byType(EmergencyPage), findsOneWidget);
    expect(find.text(names.first), findsOneWidget);
  });

  testWidgets('Arabic lays the tabs out right to left', (tester) async {
    await pumpShell(tester, (
      locale: AppLocales.arabic,
      size: defaultViewport,
      textScale: 1,
    ));

    final today = tester.getCenter(find.text('اليوم').last);
    final more = tester.getCenter(find.text('المزيد'));
    expect(today.dx, greaterThan(more.dx));
  });

  testWidgets('the tab bar is named for screen readers', (tester) async {
    await pumpShell(tester, (
      locale: AppLocales.english,
      size: defaultViewport,
      textScale: 1,
    ));

    expect(find.bySemanticsLabel('Main navigation'), findsOneWidget);
  });
}
