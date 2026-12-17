import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:urclinic_clinic_app/app/app.dart';
import 'package:urclinic_clinic_app/app/di.dart';
import 'package:urclinic_clinic_app/core/config/app_config.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/logging/app_logger.dart';
import 'package:urclinic_clinic_app/core/network/api_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error(details.exception, details.stack, 'FlutterError');
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLogger.error(error, stackTrace, 'Uncaught error');
    return true;
  };

  // Cairo ships in assets/fonts: no download on first launch, works offline.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(_fontLicenses);
  // Keep only the Lucide glyphs the app draws in release builds.
  LucideIcons.forceCompileTimeTreeShaking();

  // Portrait phones only (plan §13, decision 6).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await EasyLocalization.ensureInitialized();
  await configureDependencies();
  try {
    await sl<ApiSession>().restore();
  } on Exception {
    AppLogger.warning('Could not restore the clinic session.');
  }

  runApp(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      fallbackLocale: AppLocales.fallback,
      startLocale: AppLocales.forDevice(PlatformDispatcher.instance.locale),
      path: AppLocales.translationsPath,
      useOnlyLangCode: true,
      // Arabic needs its real plural forms (3–10 "few", 11–99 "many").
      ignorePluralRules: false,
      child: const App(),
    ),
  );
}

/// SIL OFL requires the license to travel with the font; it shows on the
/// licenses screen.
Stream<LicenseEntry> _fontLicenses() async* {
  final text = await rootBundle.loadString('assets/fonts/OFL-Cairo.txt');
  yield LicenseEntryWithLineBreaks(['Cairo'], text);
}
