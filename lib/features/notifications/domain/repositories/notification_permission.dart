/// Whether the device may show this app's alerts outside the app.
enum PushPermission {
  /// Not asked yet: the first-login sheet asks (STATUS D-015).
  notAsked,
  granted,
  denied,
}

/// The device's notification permission.
///
/// The device one asks the system; the mock serves tests. Receiving push
/// needs Firebase and the backend's push setup (STATUS D-018).
abstract interface class NotificationPermission {
  Future<PushPermission> status();

  /// Shows the device's own prompt.
  Future<PushPermission> request();

  /// Opens the device settings for this app; answers the state on return.
  Future<PushPermission> openSettings();
}
