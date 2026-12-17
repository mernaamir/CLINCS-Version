import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_palette.dart';
import 'package:urclinic_clinic_app/core/design_system/app_semantic_colors.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_text_styles.dart';

/// Light theme only: dark mode and tablets are out of scope (plan §13,
/// decision 6). Build inside `ScreenUtilInit`, because type scales with it.
abstract final class AppTheme {
  /// Canvas frames are 390 wide.
  // ASSUMPTION(design): the canvas gives no frame height; 844 is the height
  // of a 390-wide phone and only matters for ScreenUtil's minTextAdapt.
  static const designSize = Size(390, 844);

  static ThemeData light() {
    final texts = AppTextStyles.cairo();
    const colors = AppSemanticColors.light;

    const scheme = ColorScheme.light(
      primary: AppPalette.primary,
      onPrimary: AppPalette.onPrimary,
      secondary: AppPalette.navy,
      onSecondary: AppPalette.onPrimary,
      error: AppPalette.danger,
      onError: AppPalette.onPrimary,
      surface: AppPalette.surface,
      onSurface: AppPalette.ink,
      outline: AppPalette.controlLine,
      outlineVariant: AppPalette.line,
    );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.page,
      fontFamily: texts.body.fontFamily,
      textTheme: TextTheme(
        displaySmall: texts.display,
        headlineSmall: texts.headline,
        titleMedium: texts.title,
        bodyLarge: texts.bodyLarge,
        bodyMedium: texts.body,
        bodySmall: texts.caption,
        labelMedium: texts.label,
        labelSmall: texts.micro,
      ),
      extensions: [colors, texts],
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s12,
        ),
        hintStyle: texts.bodyLarge.copyWith(color: AppPalette.disabled),
        border: border(AppPalette.controlLine),
        enabledBorder: border(AppPalette.controlLine),
        focusedBorder: border(AppPalette.primary, 2),
        errorBorder: border(AppPalette.danger, 2),
        focusedErrorBorder: border(AppPalette.danger, 2),
        errorStyle: texts.caption.copyWith(color: AppPalette.danger),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppPalette.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppPalette.overlay,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.sheet),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppPalette.line,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
