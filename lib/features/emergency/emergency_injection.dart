import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/emergency/data/datasources/emergency_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/emergency/data/repositories/emergency_repository_impl.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/repositories/emergency_repository.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/bootstrap_emergency_data_source.dart';

void registerEmergencyDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<EmergencyRemoteDataSource>(
      () => BootstrapEmergencyDataSource(sl()),
    )
    ..registerLazySingleton<EmergencyRepository>(
      () => EmergencyRepositoryImpl(sl()),
    );
}
