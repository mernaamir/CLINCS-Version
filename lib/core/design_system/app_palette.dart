import 'package:flutter/painting.dart';

/// Raw colour values from the clinic design plan (§3, colour table) and the
/// canvas. Only `AppTheme` reads these; widgets use `context.colors` or the
/// `ColorScheme`, never a raw value.
abstract final class AppPalette {
  /// Primary button, header, links, selected state. 5.1:1 on white.
  static const primary = Color(0xFF0074AD);

  /// Blue text on [primarySoft]. 5.0:1.
  static const primaryInk = Color(0xFF006CA1);

  /// Important headings, numbers, text on light fills. 10.2:1.
  static const navy = Color(0xFF003C5A);

  /// Body text. 16.4:1.
  static const ink = Color(0xFF14212B);

  /// Explanations inside cards and notices. 9.7:1.
  static const inkSoft = Color(0xFF3A4651);

  /// Secondary text and labels. 7.0:1.
  static const muted = Color(0xFF4F5B66);

  /// Disabled text and in-field hints only; never text that must be read.
  static const disabled = Color(0xFF8A96A1);

  static const page = Color(0xFFF3F6F9);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFDDE4EA);
  static const controlLine = Color(0xFFCFD8E0);

  /// Secondary button, "under review" state, active tab.
  static const primarySoft = Color(0xFFE3F1F9);

  /// Cancel and undo buttons, neutral state, segmented control track.
  static const neutralSoft = Color(0xFFEEF1F4);

  /// Attended, done, published. 5.5:1.
  static const success = Color(0xFF1B6E3A);
  static const successSoft = Color(0xFFE2F3E7);

  /// Error, cancelled, delete, rejected. 4.8:1.
  static const danger = Color(0xFFC92A2A);
  static const dangerSoft = Color(0xFFFDECEC);

  /// Waiting for an action: unpublished edits, approval awaiting publish.
  /// 4.9:1.
  static const warning = Color(0xFF9A5B00);
  static const warningSoft = Color(0xFFFFF2DC);

  /// Phone booking in the schedule (R68), dependant mark in patients. 7.1:1.
  static const phone = Color(0xFF5B3E96);
  static const phoneSoft = Color(0xFFF0EDF8);

  static const onPrimary = Color(0xFFFFFFFF);

  /// Dim behind sheets: blue-black at 45% (plan §3, surfaces).
  static const overlay = Color(0x730A141E);

  /// Second line on the blue header (canvas AppHeader, NestedHeader).
  static const onHeaderMuted = Color(0xFFEAF5FB);

  /// Buttons on the blue header: white at 14% (canvas).
  static const headerControl = Color(0x24FFFFFF);

  /// "UR" of the text logo (canvas AuthTop, until D-009) and the toast
  /// action.
  static const logoAccent = Color(0xFFBFE3F5);

  /// Segmented control track and loading blocks (canvas, not in plan §3).
  static const track = Color(0xFFE6EBF0);

  /// Bottom sheet drag handle (canvas tokens "grab").
  static const sheetHandle = Color(0xFFD3DAE0);

  /// Large decorative empty-state icon (canvas TodayEmpty).
  static const iconSoft = Color(0xFF9CC6E2);

  /// The ring that pulses once when the day is done (canvas DayProgress).
  static const successPulse = Color(0xFF8FCBA2);
}
