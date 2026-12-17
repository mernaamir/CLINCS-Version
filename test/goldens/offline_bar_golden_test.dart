import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/offline_bar.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';

import '../helpers/golden.dart';
import '../helpers/pump_app.dart';

/// The offline bar (plan §8) in both languages.
void main() {
  setUpAll(initLocalizationForTests);

  for (final locale in [AppLocales.arabic, AppLocales.english]) {
    goldenTest(
      'offline bar (${locale.languageCode})',
      fileName: 'offline_bar_${locale.languageCode}',
      pumpBeforeTest: settleGolden,
      builder: () => goldenRoot(
        locale: locale,
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: OfflineBar(),
        ),
      ),
    );
  }
}
