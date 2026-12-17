import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/device_notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';

DeviceNotificationPermission _device({
  PermissionStatus current = PermissionStatus.denied,
  PermissionStatus answer = PermissionStatus.granted,
  bool throwing = false,
  void Function()? onOpen,
}) {
  var state = current;
  return DeviceNotificationPermission(
    read: () async {
      if (throwing) throw StateError('no plugin');
      return state;
    },
    ask: () async {
      if (throwing) throw StateError('no plugin');
      return state = answer;
    },
    openSystemSettings: () async {
      onOpen?.call();
      state = PermissionStatus.granted;
      return true;
    },
  );
}

void main() {
  group('status', () {
    for (final (s, expected) in [
      (PermissionStatus.granted, PushPermission.granted),
      (PermissionStatus.provisional, PushPermission.granted),
      (PermissionStatus.limited, PushPermission.granted),
      // «denied» is also «never asked» on both platforms.
      (PermissionStatus.denied, PushPermission.notAsked),
      (PermissionStatus.permanentlyDenied, PushPermission.denied),
      (PermissionStatus.restricted, PushPermission.denied),
    ]) {
      test('$s reads as $expected', () async {
        expect(await _device(current: s).status(), expected);
      });
    }
  });

  group('request', () {
    test('the user allows', () async {
      expect(await _device().request(), PushPermission.granted);
    });

    test(
      'a plain refusal just after asking is denied, not not-asked',
      () async {
        final device = _device(answer: PermissionStatus.denied);
        expect(await device.request(), PushPermission.denied);
      },
    );

    test('a permanent refusal is denied', () async {
      final device = _device(answer: PermissionStatus.permanentlyDenied);
      expect(await device.request(), PushPermission.denied);
    });
  });

  test('settings open, then the new state is read', () async {
    var opened = false;
    final device = _device(
      current: PermissionStatus.permanentlyDenied,
      onOpen: () => opened = true,
    );
    expect(await device.openSettings(), PushPermission.granted);
    expect(opened, isTrue);
  });

  test('a platform with no answer never claims alerts', () async {
    final device = _device(throwing: true);
    expect(await device.status(), PushPermission.notAsked);
    expect(await device.request(), PushPermission.denied);
  });
}
