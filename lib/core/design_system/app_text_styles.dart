import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:urclinic_clinic_app/core/design_system/app_palette.dart';

/// The eight type tokens of the clinic design plan (§3). Cairo, weights
/// 400/500/600 only, line height 1.45. Screens never build a new
/// `TextStyle`; they take one of these and adjust weight or colour.
@immutable
final class AppTextStyles extends ThemeExtension<AppTextStyles> {
  const AppTextStyles({
    required this.display,
    required this.headline,
    required this.title,
    required this.bodyLarge,
    required this.body,
    required this.caption,
    required this.label,
    required this.micro,
  });

  /// Sizes scale with the screen through ScreenUtil (decision 3), so build
  /// this inside `ScreenUtilInit`.
  factory AppTextStyles.cairo() {
    TextStyle style(double size, FontWeight weight, Color color) =>
        GoogleFonts.cairo(
          fontSize: size.sp,
          fontWeight: weight,
          height: lineHeight,
          color: color,
        );
    return AppTextStyles(
      display: style(26, FontWeight.w600, AppPalette.navy),
      headline: style(20, FontWeight.w600, AppPalette.navy),
      title: style(17, FontWeight.w600, AppPalette.navy),
      bodyLarge: style(15, FontWeight.w400, AppPalette.ink),
      body: style(14, FontWeight.w400, AppPalette.ink),
      caption: style(13, FontWeight.w400, AppPalette.muted),
      label: style(12, FontWeight.w600, AppPalette.ink),
      micro: style(11, FontWeight.w600, AppPalette.ink),
    );
  }

  static const lineHeight = 1.45;

  /// Counter numbers on "Today".
  final TextStyle display;

  /// Sheet and page titles.
  final TextStyle headline;

  /// Header and section titles.
  final TextStyle title;

  /// Main text, buttons, fields (400–600).
  final TextStyle bodyLarge;

  /// Card text, small buttons (400–600).
  final TextStyle body;

  /// Time and doctor line, help under a field.
  final TextStyle caption;

  /// Status badges, tab labels.
  final TextStyle label;

  /// Counter over an icon.
  final TextStyle micro;

  @override
  AppTextStyles copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? bodyLarge,
    TextStyle? body,
    TextStyle? caption,
    TextStyle? label,
    TextStyle? micro,
  }) => AppTextStyles(
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    bodyLarge: bodyLarge ?? this.bodyLarge,
    body: body ?? this.body,
    caption: caption ?? this.caption,
    label: label ?? this.label,
    micro: micro ?? this.micro,
  );

  @override
  AppTextStyles lerp(AppTextStyles? other, double t) {
    if (other == null) return this;
    TextStyle mix(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t)!;
    return AppTextStyles(
      display: mix(display, other.display),
      headline: mix(headline, other.headline),
      title: mix(title, other.title),
      bodyLarge: mix(bodyLarge, other.bodyLarge),
      body: mix(body, other.body),
      caption: mix(caption, other.caption),
      label: mix(label, other.label),
      micro: mix(micro, other.micro),
    );
  }
}
