import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/month_calendar.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/pages/ad_request_page.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/pages/offer_form_page.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/pages/offers_page.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// «العروض» and «اطلب إعلان» (phase 9) on the mock clinic, Sunday 6
/// December 2026, Hawalli.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  Finder page() {
    for (final type in [AdRequestPage, OfferFormPage, OffersPage]) {
      final f = find.byType(type);
      if (f.evaluate().isNotEmpty) return f;
    }
    return find.byType(Scaffold).first;
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isNotEmpty) return;
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(of: page(), matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await reveal(tester, finder);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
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

  Future<void> day(WidgetTester tester, String digits) => tap(
    tester,
    find.descendant(
      of: find.byType(MonthCalendar),
      matching: find.text(digits),
    ),
  );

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
    await tester.tap(
      find.descendant(
        of: find.byType(AppTabBar),
        matching: find.text(ar ? 'المزيد' : 'More'),
      ),
    );
    await tester.pumpAndSettle();
    final offers = find.text(ar ? 'العروض' : 'Offers');
    await tester.ensureVisible(offers);
    await tester.pumpAndSettle();
    await tester.tap(offers);
    await tester.pumpAndSettle();
  }

  testWidgets('lists the offers with their state', (tester) async {
    await start(tester);
    expect(find.byType(OffersPage), findsOneWidget);
    expect(find.text('تبييض'), findsOneWidget);
    expect(find.text('٢٠٪'), findsOneWidget);
    expect(find.text('فعّال'), findsOneWidget);
    expect(find.text('انحجز فيه موعدين'), findsOneWidget);
    expect(find.text('يبدأ بعدين'), findsOneWidget);
    expect(find.text('ما انحجز فيه للحين'), findsOneWidget);
    await reveal(tester, find.text('منتهي'));
    expect(find.text('انحجز فيه ٤ مواعيد'), findsOneWidget);
  });

  testWidgets('pausing marks the branch changed', (tester) async {
    await start(tester);
    await tap(tester, find.text('إيقاف').first);
    expect(find.text('انوقف العرض'), findsOneWidget);
    expect(find.text('موقوف'), findsNWidgets(2));
    expect(find.text('تشغيل'), findsNWidgets(2));
  });

  testWidgets('a new offer is checked, previewed and saved', (tester) async {
    await start(tester);
    await tap(tester, find.text('+ عرض جديد'));
    expect(find.byType(OfferFormPage), findsOneWidget);
    await tap(tester, find.text('حفظ العرض'));
    expect(find.text('ما ينحفظ: في خانات ناقصة أو غلط.'), findsOneWidget);
    expect(find.text('اكتب نسبة من ١ لين ١٠٠.'), findsOneWidget);

    await type(tester, 'نسبة الخصم', '25');
    await tap(tester, find.text('التخصص').last);
    await tap(tester, find.text('طب الأسنان التجميلي').last);
    await tap(tester, find.text('فينير'));
    await tap(tester, find.text('من').last);
    await day(tester, '١٠');
    await tap(tester, find.text('إلى').last);
    await day(tester, '١٠');
    expect(find.text('تاريخ النهاية لازم يكون بعد البداية.'), findsOneWidget);
    await tap(tester, find.text('إلى').last);
    await day(tester, '٢٠');

    await reveal(tester, find.text('خصم ٢٥٪'));
    expect(find.text('عيادة النور للأسنان – حولي'), findsWidgets);
    await tap(tester, find.text('حفظ العرض'));
    expect(find.byType(OffersPage), findsOneWidget);
    expect(find.text('انحفظ العرض'), findsOneWidget);
    expect(find.text('٢٥٪'), findsOneWidget);
  });

  testWidgets('«أخرى» swaps the services for the offer text', (tester) async {
    await start(tester);
    await tap(tester, find.text('+ عرض جديد'));
    await tap(tester, find.text('التخصص').last);
    await tap(tester, find.text('أخرى (اكتب العرض بنفسك)').last);
    expect(field('نص العرض'), findsOneWidget);
    expect(find.text('الخدمات'), findsNothing);
    await type(tester, 'نص العرض', 'خ' * 61);
    await tap(tester, find.text('حفظ العرض'));
    expect(find.text('نص العرض لين ٦٠ حرف.'), findsOneWidget);
  });

  testWidgets('an ad request is checked, then sent as new', (tester) async {
    await start(tester);
    await tap(tester, find.text('اطلب إعلان'));
    expect(find.byType(AdRequestPage), findsOneWidget);
    await reveal(
      tester,
      find.textContaining('رسالة الإدارة:', findRichText: true),
    );
    expect(find.text('الفترة المحجوزة: ٣ – ٩ نوفمبر'), findsOneWidget);

    await tap(tester, find.text('أرسل الطلب'));
    expect(find.text('اختار نوع الإعلان.'), findsOneWidget);

    await tap(tester, find.text('بنر').first);
    await tap(tester, find.text('يبدأ من').last);
    await day(tester, '٧');
    await tap(tester, find.text('عدد الأسابيع').last);
    await tap(tester, find.text('أسبوعين').last);
    expect(
      find.text('الفترة: الاثنين ٧ – الأحد ٢٠ ديسمبر (١٤ يوم)'),
      findsOneWidget,
    );
    await tap(tester, find.text('أرسل الطلب'));
    expect(find.text('اختر صورة البنر.'), findsOneWidget);
    await tap(tester, find.text('الأكثر بحثًا').first);
    await type(tester, 'رقم الهاتف للتواصل', '50001234');
    await tap(tester, find.text('أرسل الطلب'));
    expect(find.text('انرسل الطلب للإدارة'), findsOneWidget);
    expect(find.text('جديد'), findsNWidgets(2));
  });

  testLayouts('the offers pages fit', (tester, layout) async {
    await start(tester, layout: layout);
    expect(tester.takeException(), isNull);
    final ar = layout.locale.languageCode == 'ar';
    await tap(tester, find.text(ar ? '+ عرض جديد' : '+ New offer'));
    await tap(tester, find.text(ar ? 'حفظ العرض' : 'Save offer'));
    expect(tester.takeException(), isNull);
    await tester.tap(find.bySemanticsLabel(RegExp(r'^(رجوع|Back)$')).last);
    await tester.pumpAndSettle();
    await tap(tester, find.text(ar ? 'اطلب إعلان' : 'Request an ad'));
    await tap(tester, find.text(ar ? 'أرسل الطلب' : 'Send request'));
    expect(tester.takeException(), isNull);
  });
}
