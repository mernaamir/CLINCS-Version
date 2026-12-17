import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';

final class NotificationsState extends Equatable {
  const NotificationsState({
    this.status = LoadStatus.loading,
    this.items = const [],
    this.permission = PushPermission.notAsked,
    this.failure,
  });

  final LoadStatus status;

  /// Every branch's notifications, newest first.
  final List<ClinicNotification> items;
  final PushPermission permission;
  final Failure? failure;

  List<ClinicNotification> forBranch(String? branchId) => [
    for (final n in items)
      if (n.branchId == branchId) n,
  ];

  /// The bell's number and the branch picker's "{n} new".
  int unreadFor(String? branchId) =>
      items.where((n) => n.branchId == branchId && !n.read).length;

  NotificationsState copyWith({
    LoadStatus? status,
    List<ClinicNotification>? items,
    PushPermission? permission,
    Failure? failure,
  }) => NotificationsState(
    status: status ?? this.status,
    items: items ?? this.items,
    permission: permission ?? this.permission,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, items, permission, failure];
}
