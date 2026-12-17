import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/fake_notification_data_source.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/mock_notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';

final class _FixedClock implements Clock {
  const _FixedClock(this.value);
  final DateTime value;
  @override
  DateTime now() => value;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime(2026, 12, 6, 14, 20);
  late NotificationsCubit cubit;
  setUp(() async {
    cubit = NotificationsCubit(
      NotificationRepositoryImpl(
        FakeNotificationDataSource(
          clock: _FixedClock(now),
          bundle: DiskAssetBundle(),
          latency: Duration.zero,
        ),
      ),
      MockNotificationPermission(),
    );
    await cubit.load();
  });
  tearDown(() => cubit.close());

  test('mock times are relative to now, newest first', () {
    final items = cubit.state.items;
    expect(cubit.state.status, LoadStatus.ready);
    expect(items.first.at, now.subtract(const Duration(minutes: 4)));
    for (var i = 1; i < items.length; i++) {
      expect(items[i].at.isAfter(items[i - 1].at), isFalse);
    }
    final booking = items.firstWhere((n) => n.id == 'n-1048');
    expect(booking.appointment!.at, DateTime(2026, 12, 7, 16, 30));
  });

  test('every drawn type is in the mock', () {
    expect(cubit.state.items.map((n) => n.kind).toSet(), {
      ...NotificationKind.values,
    });
  });

  test('unread counts follow the branch, and reading lowers them', () async {
    final before = cubit.state.unreadFor('hawalli');
    expect(before, greaterThan(0));
    expect(cubit.state.unreadFor('salmiya'), 0);
    await cubit.markRead('n-1048');
    expect(cubit.state.unreadFor('hawalli'), before - 1);
    // Reading twice changes nothing.
    await cubit.markRead('n-1048');
    expect(cubit.state.unreadFor('hawalli'), before - 1);
  });

  test(
    'permission: not asked, then declined, then allowed in settings',
    () async {
      expect(cubit.state.permission, PushPermission.notAsked);
      cubit.decline();
      expect(cubit.state.permission, PushPermission.denied);
      expect(await cubit.openSettings(), PushPermission.granted);
      expect(cubit.state.permission, PushPermission.granted);
    },
  );
}
