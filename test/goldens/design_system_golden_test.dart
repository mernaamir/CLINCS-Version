import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';

import '../gallery/component_gallery.dart';
import '../helpers/golden.dart';
import '../helpers/pump_app.dart';

void main() {
  setUpAll(initLocalizationForTests);

  // easy_localization keeps one global translation table, so each
  // language gets its own golden file.
  for (final section in gallerySections) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'design system: ${section.name} (${locale.languageCode})',
        fileName: 'design_system_${section.name}_${locale.languageCode}',
        pumpBeforeTest: settleGolden,
        builder: () => goldenRoot(
          locale: locale,
          child: GallerySectionView(section: section),
        ),
      );
    }
  }
}
