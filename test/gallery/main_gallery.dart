import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';

import 'component_gallery.dart';

/// Debug entry point for the component gallery (phase 1b). Never shipped:
/// it lives under test/, outside lib/, so no build includes it.
///
/// ```powershell
/// flutter run -t test/gallery/main_gallery.dart
/// ```
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  await EasyLocalization.ensureInitialized();
  runApp(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      fallbackLocale: AppLocales.fallback,
      startLocale: AppLocales.fallback,
      path: AppLocales.translationsPath,
      useOnlyLangCode: true,
      saveLocale: false,
      ignorePluralRules: false,
      child: Builder(
        builder: (context) => ScreenUtilInit(
          designSize: AppTheme.designSize,
          minTextAdapt: true,
          builder: (context, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: const ComponentGalleryPage(),
          ),
        ),
      ),
    ),
  );
}
