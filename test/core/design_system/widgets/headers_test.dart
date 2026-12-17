import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/auth_top.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';

import '../../../helpers/pump_app.dart';

void main() {
  setUpAll(initLocalizationForTests);

  const longBranch = '[اسم العيادة] – فرع حولي الرئيسي بجانب المستشفى';

  Widget page(Widget header) => Scaffold(
    body: HeaderLayout(header: header, body: const SizedBox.expand()),
  );

  testLayouts('AppHeader fits with a long branch name', (tester, l) async {
    await tester.pumpLocalized(
      page(
        AppHeader(
          branchName: longBranch,
          dateLabel: 'الأحد ١ نوفمبر',
          unreadCount: 12,
          onBranchTap: () {},
          onNotificationsTap: () {},
        ),
      ),
      locale: l.locale,
      size: l.size,
      textScale: l.textScale,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the unread number hides at zero (R54)', (tester) async {
    Future<void> pumpWith(int unread) => tester.pumpLocalized(
      page(
        AppHeader(
          branchName: 'فرع حولي',
          dateLabel: 'الأحد ١ نوفمبر',
          unreadCount: unread,
          countLabel: (c) => '#$c',
          onBranchTap: () {},
          onNotificationsTap: () {},
        ),
      ),
    );

    await pumpWith(2);
    expect(find.text('#2'), findsOneWidget);
    await pumpWith(0);
    expect(find.text('#0'), findsNothing);
  });

  testWidgets('branch name and bell report their taps', (tester) async {
    var branch = 0;
    var bell = 0;
    await tester.pumpLocalized(
      page(
        AppHeader(
          branchName: 'فرع حولي',
          dateLabel: 'الأحد ١ نوفمبر',
          unreadCount: 0,
          onBranchTap: () => branch++,
          onNotificationsTap: () => bell++,
        ),
      ),
    );

    await tester.tap(find.text('فرع حولي'));
    await tester.tap(find.bySemanticsLabel('الإشعارات'));
    expect((branch, bell), (1, 1));
  });

  testLayouts('NestedHeader fits a long title and subtitle', (tester, l) async {
    await tester.pumpLocalized(
      page(
        const NestedHeader(
          title: 'طلبات الإعلانات والعروض الخاصة بالعيادة',
          subtitle: longBranch,
        ),
      ),
      locale: l.locale,
      size: l.size,
      textScale: l.textScale,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('NestedHeader back runs the given action', (tester) async {
    var backs = 0;
    await tester.pumpLocalized(
      page(NestedHeader(title: 'الحضور', onBack: () => backs++)),
      locale: AppLocales.english,
    );

    await tester.tap(find.bySemanticsLabel('Back'));
    expect(backs, 1);
  });

  testLayouts('AuthTop fits with back and the language switch', (
    tester,
    l,
  ) async {
    await tester.pumpLocalized(
      page(
        AuthTop(
          languageCode: l.locale.languageCode,
          onLanguageChanged: (_) {},
          onBack: () {},
        ),
      ),
      locale: l.locale,
      size: l.size,
      textScale: l.textScale,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('AuthTop switches language and hides back by default', (
    tester,
  ) async {
    String? picked;
    await tester.pumpLocalized(
      page(AuthTop(languageCode: 'ar', onLanguageChanged: (c) => picked = c)),
    );

    expect(find.text('رجوع'), findsNothing);
    await tester.tap(find.text('English'));
    expect(picked, 'en');
  });
}
