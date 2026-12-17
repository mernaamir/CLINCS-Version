import 'package:flutter/widgets.dart';

/// Motion tokens (plan §9). The longest transition is 300 ms. Nothing
/// repeats on its own or moves without a user action.
abstract final class AppMotion {
  static const standard = Cubic(0.2, 0, 0, 1);
  static const emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);
  static const emphasizedAccelerate = Cubic(0.3, 0, 1, 1);

  /// Tab switch: the old tab fades out, the new one grows in from 0.97.
  static const tabOut = Duration(milliseconds: 90);
  static const tabIn = Duration(milliseconds: 210);
  static const tabInScale = 0.97;

  /// Opening and closing a nested page (horizontal slide with fade).
  static const page = Duration(milliseconds: 250);

  static const sheetOpen = Duration(milliseconds: 300);
  static const sheetClose = Duration(milliseconds: 200);
  static const scrim = Duration(milliseconds: 200);
  static const toast = Duration(milliseconds: 200);
  static const badge = Duration(milliseconds: 150);
  static const panel = Duration(milliseconds: 200);

  /// Switch track colour and knob (canvas WeekTimes).
  static const toggle = Duration(milliseconds: 150);

  /// A card fading up into place when its screen opens (canvas DayProgress).
  static const cardIn = Duration(milliseconds: 300);
  static const cardInOffset = 6.0;
  static const dayProgress = Duration(milliseconds: 650);
  static const plusOne = Duration(milliseconds: 760);
  static const completeCheck = Duration(milliseconds: 420);
  static const completeCheckDelay = Duration(milliseconds: 180);
  static const completePulse = Duration(milliseconds: 900);

  /// The ring and title turning green when the day completes.
  static const completeColor = Duration(milliseconds: 300);

  /// [duration], or zero when the device asks for reduced motion. The change
  /// itself still shows.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}
