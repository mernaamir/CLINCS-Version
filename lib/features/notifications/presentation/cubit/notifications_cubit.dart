import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_repository.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_state.dart';

/// Notifications for every branch, shared by the header's bell, the
/// branch picker and the notifications page (a singleton).
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository, this._permission)
    : super(const NotificationsState());

  final NotificationRepository _repository;
  final NotificationPermission _permission;
  int _loadRevision = 0;

  Future<void> load() async {
    final revision = ++_loadRevision;
    emit(state.copyWith(status: LoadStatus.loading));
    // A "Not now" from this run stays: the device itself was never asked.
    final device = await _permission.status();
    if (isClosed || revision != _loadRevision) return;
    final permission = device == PushPermission.notAsked
        ? state.permission
        : device;
    final result = await _repository.load();
    if (isClosed || revision != _loadRevision) return;
    switch (result) {
      case Ok(:final value):
        emit(
          NotificationsState(
            status: LoadStatus.ready,
            items: value,
            permission: permission,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: LoadStatus.failure,
            permission: permission,
            failure: failure,
          ),
        );
    }
  }

  /// Opening a notification marks it read (KB). Shown read at once; the
  /// server copy follows.
  Future<void> markRead(String id) async {
    if (state.items.every((n) => n.id != id || n.read)) return;
    emit(
      state.copyWith(
        items: [for (final n in state.items) n.id == id ? n.markedRead() : n],
      ),
    );
    await _repository.markRead(id);
  }

  /// "Continue" on the first-login sheet: the device asks next.
  Future<PushPermission> allow() async {
    final permission = await _permission.request();
    emit(state.copyWith(permission: permission));
    return permission;
  }

  /// "Not now" on the first-login sheet.
  void decline() => emit(state.copyWith(permission: PushPermission.denied));

  /// "Open device settings" on the notifications page banner.
  Future<PushPermission> openSettings() async {
    final permission = await _permission.openSettings();
    emit(state.copyWith(permission: permission));
    return permission;
  }

  /// Back to the start, for the next account (sign out). The device's
  /// answer about alerts stays: it belongs to the device.
  void reset() {
    _loadRevision++;
    emit(NotificationsState(permission: state.permission));
  }
}
