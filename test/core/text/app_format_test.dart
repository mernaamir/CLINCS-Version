import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/text/bidi_isolate.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(initLocalizationForTests);

  /// Runs [check] with translations loaded for [locale].
  Future<void> inLocale(
    WidgetTester tester,
    Locale locale,
    void Function(AppFormat format) check,
  ) async {
    late AppFormat format;
    await tester.pumpLocalized(
      Builder(
        builder: (context) {
          format = AppFormat.of(context);
          return const SizedBox();
        },
      ),
      locale: locale,
    );
    check(format);
  }

  // 1 November 2026 is a Sunday.
  final sunday = DateTime(2026, 11, 1, 16, 30);

  testWidgets('Arabic shows Eastern Arabic digits and Arabic names', (
    tester,
  ) async {
    await inLocale(tester, AppLocales.arabic, (f) {
      expect(f.number(2026), '٢٠٢٦');
      expect(f.date(sunday, withWeekday: true), 'الأحد ١ نوفمبر');
      expect(f.time(sunday), '٤:٣٠ مساءً');
    });
  });

  testWidgets('English shows Latin digits and English names', (tester) async {
    await inLocale(tester, AppLocales.english, (f) {
      expect(
        f.date(sunday, withWeekday: true, withYear: true),
        'Sunday 1 November 2026',
      );
      expect(f.time(sunday), '4:30 PM');
    });
  });

  testWidgets('noon starts the PM period, midnight shows 12 (R3)', (
    tester,
  ) async {
    await inLocale(tester, AppLocales.english, (f) {
      expect(f.time(DateTime(2026, 1, 1, 12)), '12:00 PM');
      expect(f.time(DateTime(2026, 1, 1, 0, 5)), '12:05 AM');
    });
  });

  testWidgets('phones are grouped and kept left-to-right', (tester) async {
    await inLocale(tester, AppLocales.english, (f) {
      expect(f.phone('96550001234'), BidiIsolate.ltr('+965 5000 1234'));
    });
  });

  testWidgets('Arabic phones keep their group order', (tester) async {
    await inLocale(tester, AppLocales.arabic, (f) {
      final m = BidiIsolate.lrm;
      expect(f.phone('50001846'), BidiIsolate.ltr('+٩٦٥ $m٥٠٠٠ $m١٨٤٦'));
    });
  });
}
