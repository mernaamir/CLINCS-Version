import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/appointment_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/catalogue_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/patient_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/profile_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/schedule_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/timetable_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/appointment_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/catalogue_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/patient_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/profile_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/schedule_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/timetable_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/patient_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/profile_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/schedule_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/timetable_repository.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_catalogue_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_profile_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_schedule_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/bootstrap_appointment_data_source.dart';

void registerAppointmentDependencies(GetIt sl) {
  sl
    // One snapshot behind every appointment view, so each sees the others'
    // bookings.
    ..registerLazySingleton<AppointmentRemoteDataSource>(
      () => ApiAppointmentDataSource(sl(), sl(), sl()),
    )
    ..registerLazySingleton<BootstrapAppointmentDataSource>(
      () => BootstrapAppointmentDataSource(sl(), sl()),
    )
    ..registerLazySingleton<ScheduleRemoteDataSource>(
      () => ApiScheduleDataSource(sl(), sl(), sl()),
    )
    ..registerLazySingleton<PatientRemoteDataSource>(
      () => sl<BootstrapAppointmentDataSource>(),
    )
    ..registerLazySingleton<TimetableRemoteDataSource>(
      () => sl<BootstrapAppointmentDataSource>(),
    )
    ..registerLazySingleton<CatalogueRemoteDataSource>(
      () => ApiCatalogueDataSource(sl(), sl(), sl()),
    )
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ApiProfileDataSource(sl(), sl()),
    )
    ..registerLazySingleton<AppointmentRepository>(
      () => AppointmentRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ScheduleRepository>(
      () => ScheduleRepositoryImpl(sl()),
    )
    ..registerLazySingleton<PatientRepository>(
      () => PatientRepositoryImpl(sl()),
    )
    ..registerLazySingleton<TimetableRepository>(
      () => TimetableRepositoryImpl(sl()),
    )
    ..registerLazySingleton<CatalogueRepository>(
      () => CatalogueRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl()),
    );
}
