import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:urclinic_clinic_app/core/design_system/app_palette.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme.dart';

import 'pump_app.dart';

/// The canvas phone: goldens show the design at its drawn size.
const goldenCanvas = Size(390, 844);

/// [child] inside the app's localization, ScreenUtil (fixed to the canvas
/// size, not the golden surface) and theme. A [page] fills the whole
/// canvas phone; otherwise the child sits on the page colour at its own
/// height (ADR 0009).
Widget goldenRoot({
  required Locale locale,
  required Widget child,
  bool page = false,
}) {
  ScreenUtil.configure(
    data: const MediaQueryData(size: goldenCanvas),
    designSize: AppTheme.designSize,
    minTextAdapt: true,
    splitScreenMode: false,
  );
  final themed = localizedTestRoot(
    locale: locale,
    child: Builder(
      builder: (context) => Localizations.override(
        context: context,
        locale: context.locale,
        delegates: context.localizationDelegates,
        child: Theme(
          data: AppTheme.light(),
          child: page
              ? child
              : Material(
                  color: AppPalette.page,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: child,
                  ),
                ),
        ),
      ),
    ),
  );
  return page
      ? MediaQuery(
          data: const MediaQueryData(size: goldenCanvas),
          child: SizedBox.fromSize(size: goldenCanvas, child: themed),
        )
      : SizedBox(width: goldenCanvas.width, child: themed);
}

/// Loads translations and Cairo, then settles.
Future<void> settleGolden(WidgetTester tester) async {
  await tester.pumpUntilLocalized();
  await tester.runAsync(GoogleFonts.pendingFonts);
  await tester.pumpAndSettle();
}
