import 'package:flutter/widgets.dart';

abstract final class AppLocales {
  static const arabic = Locale('ar');
  static const english = Locale('en');

  static const supported = [arabic, english];

  /// Arabic is the default interface language (R1).
  static const fallback = arabic;

  static const translationsPath = 'assets/translations';

  /// Before sign-in the interface follows the device when it is Arabic or
  /// English, otherwise English (shared behaviour). A language picked in
  /// the app is saved and wins over this.
  static Locale forDevice(Locale device) =>
      device.languageCode == arabic.languageCode ? arabic : english;
}
