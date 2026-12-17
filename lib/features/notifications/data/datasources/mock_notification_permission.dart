import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';

/// Stands in for the device: the prompt and the settings screen both
/// allow notifications.
final class MockNotificationPermission implements NotificationPermission {
  MockNotificationPermission({PushPermission initial = PushPermission.notAsked})
    : _state = initial;

  PushPermission _state;

  @override
  Future<PushPermission> status() async => _state;

  @override
  Future<PushPermission> request() async => _state = PushPermission.granted;

  @override
  Future<PushPermission> openSettings() async =>
      _state = PushPermission.granted;
}
