import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';

/// The notifications API. Throws `ApiException`; the repository maps it.
abstract interface class NotificationRemoteDataSource {
  Future<List<ClinicNotification>> load();

  Future<void> markRead(String id);
}
