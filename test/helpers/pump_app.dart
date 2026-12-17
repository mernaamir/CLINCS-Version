import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';

/// Canvas width, the narrowest phone, and a wide phone (decision 3).
const defaultViewport = Size(390, 844);
const narrowViewport = Size(320, 640);
const wideViewport = Size(430, 932);

/// The plan's text-size target: 130% with no clipping (plan §11).
const largeTextScale = 1.3;

/// Call from `setUpAll` in any test that mounts `EasyLocalization`.
Future<void> initLocalizationForTests() async {
  SharedPreferences.setMockInitialValues({});
  GoogleFonts.config.allowRuntimeFetching = false;
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
}

/// Reads translations straight from disk so tests don't depend on asset
/// bundling timing.
class FileAssetLoader extends AssetLoader {
  const FileAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('assets/translations/${locale.languageCode}.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}

/// Wraps [child] in the app's localization setup.
Widget localizedTestRoot({required Locale locale, required Widget child}) =>
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      fallbackLocale: AppLocales.fallback,
      path: AppLocales.translationsPath,
      assetLoader: const FileAssetLoader(),
      startLocale: locale,
      saveLocale: false,
      useOnlyLangCode: true,
      ignorePluralRules: false,
      child: child,
    );

/// One layout under test: a language, a phone size, a text scale.
typedef LayoutCase = ({Locale locale, Size size, double textScale});

/// Registers [body] once per language × phone width (320, 390, 430) × text
/// scale (100%, 130%), named "[description] (ar, 320dp, 130%)" — the
/// Definition of Done matrix. Light only: dark mode is out of scope.
void testLayouts(
  String description,
  Future<void> Function(WidgetTester tester, LayoutCase layout) body,
) {
  for (final locale in AppLocales.supported) {
    for (final size in [narrowViewport, defaultViewport, wideViewport]) {
      for (final textScale in [1.0, largeTextScale]) {
        testWidgets(
          '$description (${locale.languageCode}, '
          '${size.width.toInt()}dp, ${(textScale * 100).round()}%)',
          (tester) =>
              body(tester, (locale: locale, size: size, textScale: textScale)),
        );
      }
    }
  }
}

extension PumpApp on WidgetTester {
  void setLayout({required Size size, double textScale = 1}) {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
  }

  /// Pumps [home] inside localization, ScreenUtil and the app theme.
  Future<void> pumpLocalized(
    Widget home, {
    Locale locale = AppLocales.arabic,
    Size size = defaultViewport,
    double textScale = 1,
  }) async {
    setLayout(size: size, textScale: textScale);
    await pumpWidget(
      localizedTestRoot(
        locale: locale,
        child: ScreenUtilInit(
          designSize: AppTheme.designSize,
          minTextAdapt: true,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light(),
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: home,
          ),
        ),
      ),
    );
    await pumpUntilLocalized();
  }

  /// Translations load asynchronously; a few frames are enough with
  /// [FileAssetLoader]. Avoids `pumpAndSettle`, which hangs on spinners.
  Future<void> pumpUntilLocalized() async {
    for (var i = 0; i < 5; i++) {
      await pump();
    }
  }
}
