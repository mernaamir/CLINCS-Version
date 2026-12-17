import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/pages/doctors_page.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/pages/profile_page.dart';

import '../helpers/auth_fakes.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

/// «ملف العيادة» (phase 9) on the mock clinic. Hawalli is complete and has
/// saved changes; Mangaf was approved but has no English address, a map
/// link the server can't place and no speciality, so «نشر» is refused.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  const hawalli = 'عيادة النور للأسنان – حولي';

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    if (finder.evaluate().isNotEmpty) return;
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ProfilePage),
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

  /// Inside a sheet, which scrolls on its own.
  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Back to the top of the page.
  Future<void> top(WidgetTester tester) async {
    await tester.drag(
      find
          .descendant(
            of: find.byType(ProfilePage),
            matching: find.byType(Scrollable),
          )
          .first,
      const Offset(0, 4000),
    );
    await tester.pumpAndSettle();
  }

  Finder tab(String label) =>
      find.descendant(of: find.byType(AppTabBar), matching: find.text(label));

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

  Future<void> launch(WidgetTester tester, {LayoutCase? layout}) async {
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
  }

  /// From «المزيد», on Hawalli.
  Future<void> start(WidgetTester tester, {LayoutCase? layout}) async {
    await launch(tester, layout: layout);
    final ar = (layout?.locale ?? AppLocales.arabic).languageCode == 'ar';
    await tester.tap(tab(ar ? 'المزيد' : 'More'));
    await tester.pumpAndSettle();
    await press(tester, find.text(ar ? 'ملف العيادة' : 'Clinic profile'));
  }

  testWidgets('the logo button picks an image and supports cancellation', (
    tester,
  ) async {
    final previous = ImagePickerPlatform.instance;
    final gallery = _FakeGallery();
    ImagePickerPlatform.instance = gallery;
    addTearDown(() => ImagePickerPlatform.instance = previous);

    await start(tester);
    await reveal(tester, find.text('+ إضافة صور'));
    final logoButton = find.widgetWithText(AppButton, 'تغيير').first;
    await tap(tester, logoButton);

    expect(gallery.requests, [ImageSource.gallery]);
    expect(tester.widget<AppButton>(logoButton).disabledReason, isNull);
    expect(find.text('تم رفع الشعار.'), findsNothing);

    gallery.selected = XFile.fromData(
      Uint8List.fromList([1, 2, 3]),
      path: 'branch-logo.png',
      name: 'branch-logo.png',
      mimeType: 'image/png',
    );
    await tap(tester, logoButton);

    expect(gallery.requests, [ImageSource.gallery, ImageSource.gallery]);
    expect(sl<ProfileCubit>().state.data?.branchLogo?.id, 'branch-logo.png');
    expect(find.text('تم رفع الشعار.'), findsOneWidget);
  });

  Future<void> pick(WidgetTester tester, String branch) async {
    await tester.tap(find.text(hawalli).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('عيادة النور للأسنان – $branch').last);
    // Let the switch toast go.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the saved profile', (tester) async {
    await start(tester);
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text('عندك تعديلات محفوظة ما انتشرت'), findsOneWidget);
    expect(find.text('فرع حولي'), findsOneWidget);
    expect(find.text('✓ تم تحديد الموقع'), findsOneWidget);
    await reveal(tester, find.text('الجمعة'));
    expect(find.text('مغلق'), findsWidgets);
    await reveal(tester, find.text('الخليج للتأمين'));
    await reveal(tester, find.text('+ إضافة صور'));
    expect(find.text('حذف الصورة ١'), findsNothing);
    expect(find.byTooltip('حذف الصورة ١'), findsOneWidget);
  });

  testWidgets('an empty field blocks «حفظ», then it saves', (tester) async {
    await start(tester);
    await type(tester, 'اسم الفرع بالعربي', '   ');
    await tap(tester, find.text('حفظ'));
    expect(find.text('ما ينحفظ: في خانات ناقصة أو غلط.'), findsOneWidget);
    expect(
      find.text('اكتب اسم الفرع بالعربي. المسافات بس ما تنحسب.'),
      findsOneWidget,
    );
    await type(tester, 'اسم الفرع بالعربي', 'فرع حولي');
    await tap(tester, find.text('حفظ'));
    expect(find.text('انحفظ ملف العيادة'), findsOneWidget);
    expect(find.text('ما ينحفظ: في خانات ناقصة أو غلط.'), findsNothing);
  });

  testWidgets('a period that ends before it starts is marked', (tester) async {
    await start(tester);
    await tap(tester, find.text('فتح اليوم'));
    expect(find.text('بداية الفترة · الجمعة'), findsOneWidget);
    await press(tester, find.text('٤:٠٠'));
    await press(tester, find.text('اختيار ٤:٠٠ مساءً'));
    expect(find.text('نهاية الفترة · الجمعة'), findsOneWidget);
    await press(tester, find.text('٢:٠٠'));
    await press(tester, find.text('اختيار ٢:٠٠ مساءً'));
    expect(find.text('نهاية الفترة لازم تكون بعد بدايتها.'), findsOneWidget);
    final friday = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == 'الجمعة',
    );
    await tap(
      tester,
      find.descendant(of: friday, matching: find.byTooltip('حذف الفترة')),
    );
    expect(
      find.descendant(of: friday, matching: find.text('فتح اليوم')),
      findsOneWidget,
    );
    expect(find.text('نهاية الفترة لازم تكون بعد بدايتها.'), findsNothing);
  });

  testWidgets('a refused «نشر» opens the profile with what is missing', (
    tester,
  ) async {
    await launch(tester);
    await pick(tester, 'المنقف');
    await tester.tap(find.text('نشر'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text('ما انشر الفرع. ناقص ٣ خانات:'), findsOneWidget);
    expect(find.text('العنوان بالإنجليزي'), findsOneWidget);
    expect(find.text('رابط خرائط جوجل: ما قدرنا نحدد الموقع'), findsOneWidget);
    expect(
      find.text('اكتب العنوان بالإنجليزي. المسافات بس ما تنحسب.'),
      findsOneWidget,
    );

    // The list follows the form.
    await type(tester, 'العنوان بالإنجليزي', 'Block 4, Street 20');
    await top(tester);
    expect(find.text('ما انشر الفرع. ناقص خانتين:'), findsOneWidget);

    // A missing speciality is fixed on its own page.
    await tap(tester, find.text('تخصص واحد على الأقل، من «التخصصات والأطباء»'));
    expect(find.byType(DoctorsPage), findsOneWidget);
  });

  testLayouts('the clinic profile fits', (tester, layout) async {
    await start(tester, layout: layout);
    expect(tester.takeException(), isNull);
    final ar = layout.locale.languageCode == 'ar';
    await tap(tester, find.text(ar ? '+ إضافة صور' : '+ Add photos'));
    expect(tester.takeException(), isNull);
  });
}

class _FakeGallery extends ImagePickerPlatform {
  final requests = <ImageSource>[];
  XFile? selected;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    requests.add(source);
    return selected;
  }
}
