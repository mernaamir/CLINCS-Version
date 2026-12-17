import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/device_notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/notification_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_repository.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/bootstrap_notification_data_source.dart';

void registerNotificationDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<NotificationRemoteDataSource>(
      () => BootstrapNotificationDataSource(sl(), sl()),
    )
    ..registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(sl()),
    )
    // Permission is managed by the device.
    ..registerLazySingleton<NotificationPermission>(
      DeviceNotificationPermission.new,
    )
    // Shared by the bell, the branch picker and the page.
    ..registerLazySingleton<NotificationsCubit>(
      () => NotificationsCubit(sl(), sl()),
    );
}
