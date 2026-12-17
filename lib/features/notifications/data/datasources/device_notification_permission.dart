import 'package:permission_handler/permission_handler.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';

/// The phone's own notification permission, through `permission_handler`
/// (owner approved the package, STATUS D-018).
///
/// The plugin cannot tell «never asked» from «denied once» on Android, nor
/// «not determined» on iOS (both read `denied`). So `status` reads `denied`
/// as [PushPermission.notAsked]: the first-login sheet may ask again, and
/// the system only prompts while it still can. A `permanentlyDenied` or
/// `restricted` answer, or a refusal just after [request], is
/// [PushPermission.denied] (STATUS D-069).
final class DeviceNotificationPermission implements NotificationPermission {
  DeviceNotificationPermission({
    Future<PermissionStatus> Function()? read,
    Future<PermissionStatus> Function()? ask,
    Future<bool> Function()? openSystemSettings,
  }) : _read = read ?? (() => Permission.notification.status),
       _ask = ask ?? (() => Permission.notification.request()),
       _open = openSystemSettings ?? openAppSettings;

  final Future<PermissionStatus> Function() _read;
  final Future<PermissionStatus> Function() _ask;
  final Future<bool> Function() _open;

  @override
  Future<PushPermission> status() async => _map(await _safe(_read));

  @override
  Future<PushPermission> request() async {
    final result = await _safe(_ask);
    // Just asked: a plain refusal is a refusal, not «not asked».
    return result == PermissionStatus.denied
        ? PushPermission.denied
        : _map(result);
  }

  @override
  Future<PushPermission> openSettings() async {
    try {
      await _open();
    } on Object {
      // No settings screen to open: fall through to the current state.
    }
    return status();
  }

  /// No platform answer (a test, an unsupported platform) reads as `denied`
  /// from the plugin, so the app never claims alerts it cannot show.
  Future<PermissionStatus> _safe(Future<PermissionStatus> Function() f) async {
    try {
      return await f();
    } on Object {
      return PermissionStatus.denied;
    }
  }

  static PushPermission _map(PermissionStatus s) => switch (s) {
    PermissionStatus.granted ||
    PermissionStatus.provisional ||
    PermissionStatus.limited => PushPermission.granted,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted => PushPermission.denied,
    PermissionStatus.denied => PushPermission.notAsked,
  };
}
