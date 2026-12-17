/// Spacing scale shared with the patient app (plan §3, approved
/// 2026-12-05): 2, 6, 8, 10, 12, 14, 16, 24.
abstract final class AppSpacing {
  static const s2 = 2.0;
  static const s6 = 6.0;
  static const s8 = 8.0;
  static const s10 = 10.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s24 = 24.0;

  /// Side margin of every page.
  static const screenGutter = s16;

  /// Inner padding of a card.
  static const cardPadding = s16;

  /// Gap between cards.
  static const cardGap = s12;

  /// Gap between page sections.
  static const sectionGap = s24;
}

/// Corner radii (plan §3).
abstract final class AppRadius {
  /// Status badge.
  static const badge = 8.0;

  /// Item inside a segmented control.
  static const toggleItem = 10.0;

  /// Button and field. Also the tab item in the canvas tab bar.
  static const control = 12.0;

  /// Card, bar, panel, toast.
  static const card = 16.0;

  /// Bottom sheet and dialog.
  static const sheet = 22.0;

  /// Top edge of the content under the blue header.
  static const headerEdge = 24.0;
}

/// Sizes that must not scale with the screen (never `.w`/`.h` on them).
abstract final class AppSizes {
  /// Every interactive element, whatever it looks like (plan §11).
  static const minTapTarget = 44.0;

  /// Text field height.
  static const field = 46.0;

  /// Filled primary button height.
  static const primaryButton = 50.0;

  /// Line icons (plan §3).
  static const icon = 24.0;

  /// Tab bar icons, as sized in the canvas TabBar panel.
  static const tabIcon = 22.0;
}
