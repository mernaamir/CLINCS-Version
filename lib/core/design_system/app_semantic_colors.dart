import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_palette.dart';

/// Colours the `ColorScheme` has no slot for: text tones, lines and the
/// status pairs (plan §12: status colours live in a ThemeExtension).
@immutable
final class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.primaryInk,
    required this.navy,
    required this.ink,
    required this.inkSoft,
    required this.muted,
    required this.disabled,
    required this.page,
    required this.line,
    required this.controlLine,
    required this.primarySoft,
    required this.neutralSoft,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warning,
    required this.warningSoft,
    required this.phone,
    required this.phoneSoft,
    required this.overlay,
    required this.logoAccent,
    required this.track,
    required this.sheetHandle,
    required this.iconSoft,
    required this.toastAction,
    required this.successPulse,
    required this.headerControl,
    required this.onHeaderMuted,
  });

  static const light = AppSemanticColors(
    primaryInk: AppPalette.primaryInk,
    navy: AppPalette.navy,
    ink: AppPalette.ink,
    inkSoft: AppPalette.inkSoft,
    muted: AppPalette.muted,
    disabled: AppPalette.disabled,
    page: AppPalette.page,
    line: AppPalette.line,
    controlLine: AppPalette.controlLine,
    primarySoft: AppPalette.primarySoft,
    neutralSoft: AppPalette.neutralSoft,
    success: AppPalette.success,
    successSoft: AppPalette.successSoft,
    danger: AppPalette.danger,
    dangerSoft: AppPalette.dangerSoft,
    warning: AppPalette.warning,
    warningSoft: AppPalette.warningSoft,
    phone: AppPalette.phone,
    phoneSoft: AppPalette.phoneSoft,
    overlay: AppPalette.overlay,
    onHeaderMuted: AppPalette.onHeaderMuted,
    headerControl: AppPalette.headerControl,
    logoAccent: AppPalette.logoAccent,
    track: AppPalette.track,
    sheetHandle: AppPalette.sheetHandle,
    iconSoft: AppPalette.iconSoft,
    toastAction: AppPalette.logoAccent,
    successPulse: AppPalette.successPulse,
  );

  final Color primaryInk;
  final Color navy;
  final Color ink;
  final Color inkSoft;
  final Color muted;
  final Color disabled;
  final Color page;
  final Color line;
  final Color controlLine;
  final Color primarySoft;
  final Color neutralSoft;
  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warning;
  final Color warningSoft;
  final Color phone;
  final Color phoneSoft;
  final Color overlay;

  /// Second line on the blue header (date, branch).
  final Color onHeaderMuted;

  /// Fill of buttons on the blue header: white at 14%.
  final Color headerControl;

  /// The "UR" of the text logo on the blue header.
  final Color logoAccent;

  /// Segmented control track and loading blocks (canvas #E6EBF0).
  final Color track;

  /// Drag handle on bottom sheets.
  final Color sheetHandle;

  /// Large decorative icon of an empty state.
  final Color iconSoft;

  /// Action text ("Undo") on the navy toast.
  final Color toastAction;

  /// Decorative completion pulse.
  final Color successPulse;

  @override
  AppSemanticColors copyWith({
    Color? primaryInk,
    Color? navy,
    Color? ink,
    Color? inkSoft,
    Color? muted,
    Color? disabled,
    Color? page,
    Color? line,
    Color? controlLine,
    Color? primarySoft,
    Color? neutralSoft,
    Color? success,
    Color? successSoft,
    Color? danger,
    Color? dangerSoft,
    Color? warning,
    Color? warningSoft,
    Color? phone,
    Color? phoneSoft,
    Color? overlay,
    Color? onHeaderMuted,
    Color? headerControl,
    Color? logoAccent,
    Color? track,
    Color? sheetHandle,
    Color? iconSoft,
    Color? toastAction,
    Color? successPulse,
  }) => AppSemanticColors(
    primaryInk: primaryInk ?? this.primaryInk,
    navy: navy ?? this.navy,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    muted: muted ?? this.muted,
    disabled: disabled ?? this.disabled,
    page: page ?? this.page,
    line: line ?? this.line,
    controlLine: controlLine ?? this.controlLine,
    primarySoft: primarySoft ?? this.primarySoft,
    neutralSoft: neutralSoft ?? this.neutralSoft,
    success: success ?? this.success,
    successSoft: successSoft ?? this.successSoft,
    danger: danger ?? this.danger,
    dangerSoft: dangerSoft ?? this.dangerSoft,
    warning: warning ?? this.warning,
    warningSoft: warningSoft ?? this.warningSoft,
    phone: phone ?? this.phone,
    phoneSoft: phoneSoft ?? this.phoneSoft,
    overlay: overlay ?? this.overlay,
    onHeaderMuted: onHeaderMuted ?? this.onHeaderMuted,
    headerControl: headerControl ?? this.headerControl,
    logoAccent: logoAccent ?? this.logoAccent,
    track: track ?? this.track,
    sheetHandle: sheetHandle ?? this.sheetHandle,
    iconSoft: iconSoft ?? this.iconSoft,
    toastAction: toastAction ?? this.toastAction,
    successPulse: successPulse ?? this.successPulse,
  );

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppSemanticColors(
      primaryInk: mix(primaryInk, other.primaryInk),
      navy: mix(navy, other.navy),
      ink: mix(ink, other.ink),
      inkSoft: mix(inkSoft, other.inkSoft),
      muted: mix(muted, other.muted),
      disabled: mix(disabled, other.disabled),
      page: mix(page, other.page),
      line: mix(line, other.line),
      controlLine: mix(controlLine, other.controlLine),
      primarySoft: mix(primarySoft, other.primarySoft),
      neutralSoft: mix(neutralSoft, other.neutralSoft),
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      phone: mix(phone, other.phone),
      phoneSoft: mix(phoneSoft, other.phoneSoft),
      overlay: mix(overlay, other.overlay),
      onHeaderMuted: mix(onHeaderMuted, other.onHeaderMuted),
      headerControl: mix(headerControl, other.headerControl),
      logoAccent: mix(logoAccent, other.logoAccent),
      track: mix(track, other.track),
      sheetHandle: mix(sheetHandle, other.sheetHandle),
      iconSoft: mix(iconSoft, other.iconSoft),
      toastAction: mix(toastAction, other.toastAction),
      successPulse: mix(successPulse, other.successPulse),
    );
  }
}
