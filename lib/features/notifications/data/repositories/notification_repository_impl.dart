import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/notification_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_repository.dart';

final class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl(this._remote);

  final NotificationRemoteDataSource _remote;

  @override
  Future<Result<List<ClinicNotification>>> load() => guard(_remote.load);

  @override
  Future<Result<void>> markRead(String id) => guard(() => _remote.markRead(id));
}
