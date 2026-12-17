import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';

abstract interface class NotificationRepository {
  /// Every branch's notifications, newest first.
  Future<Result<List<ClinicNotification>>> load();

  /// Opening a notification marks it read (KB).
  Future<Result<void>> markRead(String id);
}
