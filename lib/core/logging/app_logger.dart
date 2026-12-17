import 'dart:developer' as developer;

/// The one place the app logs. A crash reporter plugs in here later.
abstract final class AppLogger {
  static void info(String message) =>
      developer.log(message, name: 'urclinic', level: 800);

  static void warning(String message) =>
      developer.log(message, name: 'urclinic', level: 900);

  static void error(Object error, StackTrace? stackTrace, String message) =>
      developer.log(
        message,
        name: 'urclinic',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
}
