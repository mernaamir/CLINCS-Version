/// Form checks drawn in the canvas (Main, LoginErrors, Register). Sign-in
/// checks only that fields are filled; registration also checks the
/// email's shape.
abstract final class AuthValidators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static bool isBlank(String value) => value.trim().isEmpty;

  static bool isEmail(String value) => _email.hasMatch(value.trim());
}
