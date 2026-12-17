import 'package:urclinic_clinic_app/core/connectivity/connectivity_cubit.dart';
import 'package:urclinic_clinic_app/core/connectivity/connectivity_monitor.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_cubit.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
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
import 'package:urclinic_clinic_app/features/branches/data/datasources/fake_branch_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/data/repositories/branch_repository_impl.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/delete_doctor/cubit/delete_doctor_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_cubit.dart';
import 'package:urclinic_clinic_app/features/emergency/data/datasources/fake_emergency_data_source.dart';
import 'package:urclinic_clinic_app/features/emergency/data/repositories/emergency_repository_impl.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/repositories/emergency_repository.dart';
import 'package:urclinic_clinic_app/features/new_branch/presentation/cubit/new_branch_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/fake_notification_data_source.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/mock_notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/data/datasources/fake_offer_data_source.dart';
import 'package:urclinic_clinic_app/features/offers/data/repositories/offer_repository_impl.dart';
import 'package:urclinic_clinic_app/features/offers/domain/repositories/offer_repository.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_cubit.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/cubit/patients_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/cubit/schedule_cubit.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

import 'disk_asset_bundle.dart';

/// A fixed "now" for tests: Sunday 6 December 2026, 2:20 pm Kuwait time.
final class FixedClock implements Clock {
  FixedClock([DateTime? value]) : value = value ?? testNow;

  DateTime value;

  @override
  DateTime now() => value;
}

final testNow = DateTime(2026, 12, 6, 14, 20);

/// Registers the frame's mock branches, notifications, today's
/// appointments and emergencies, and the clock, read
/// from disk with no delay so they answer inside the fake clock. Alerts
/// start allowed unless a test is about the first-login sheet.
void registerShellFakes({
  PushPermission permission = PushPermission.granted,
  Clock? clock,
}) {
  final now = clock ?? FixedClock();
  sl
    ..registerSingleton<Clock>(now)
    ..registerSingleton<ConnectivityMonitor>(MockConnectivityMonitor())
    ..registerFactory<ConnectivityCubit>(
      () => ConnectivityCubit(sl<ConnectivityMonitor>()),
    )
    // The data source stays reachable: a test plays the admin's answer
    // through it.
    ..registerLazySingleton<FakeBranchDataSource>(
      () => FakeBranchDataSource(
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
        check: () => sl<FakeAppointmentDataSource>(),
        profiles: () => sl<FakeAppointmentDataSource>(),
        clock: now,
      ),
    )
    ..registerLazySingleton<BranchCubit>(
      () => BranchCubit(BranchRepositoryImpl(sl<FakeBranchDataSource>())),
    )
    ..registerLazySingleton<NotificationsCubit>(
      () => NotificationsCubit(
        NotificationRepositoryImpl(
          FakeNotificationDataSource(
            clock: now,
            bundle: DiskAssetBundle(),
            latency: Duration.zero,
          ),
        ),
        MockNotificationPermission(initial: permission),
      ),
    )
    ..registerLazySingleton<FakeAppointmentDataSource>(
      () => FakeAppointmentDataSource(
        clock: now,
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
      ),
    )
    ..registerLazySingleton<AppointmentRepository>(
      () => AppointmentRepositoryImpl(sl<FakeAppointmentDataSource>()),
    )
    ..registerLazySingleton<ScheduleRepository>(
      () => ScheduleRepositoryImpl(sl<FakeAppointmentDataSource>()),
    )
    ..registerLazySingleton<EmergencyRepository>(
      () => EmergencyRepositoryImpl(
        FakeEmergencyDataSource(
          clock: now,
          bundle: DiskAssetBundle(),
          latency: Duration.zero,
        ),
      ),
    )
    ..registerLazySingleton<PatientRepository>(
      () => PatientRepositoryImpl(sl<FakeAppointmentDataSource>()),
    )
    ..registerLazySingleton<TimetableRepository>(
      () => TimetableRepositoryImpl(sl<FakeAppointmentDataSource>()),
    )
    ..registerLazySingleton<TodayCubit>(() => TodayCubit(sl(), sl(), sl()))
    ..registerLazySingleton<ScheduleCubit>(
      () => ScheduleCubit(sl(), sl(), sl()),
    )
    ..registerLazySingleton<PatientsCubit>(() => PatientsCubit(sl()))
    ..registerLazySingleton<AllAppointmentsCubit>(
      () => AllAppointmentsCubit(sl(), sl(), sl()),
    )
    ..registerLazySingleton<CatalogueRepository>(
      () => CatalogueRepositoryImpl(sl<FakeAppointmentDataSource>()),
    )
    ..registerLazySingleton<DoctorsCubit>(() => DoctorsCubit(sl()))
    ..registerFactory<DeleteDoctorCubit>(() => DeleteDoctorCubit(sl(), sl()))
    ..registerLazySingleton<TimesCubit>(() => TimesCubit(sl(), sl(), sl()))
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(sl<FakeAppointmentDataSource>()),
    )
    ..registerLazySingleton<ProfileCubit>(() => ProfileCubit(sl(), sl()))
    // The auth repository comes from the test that needs a password.
    ..registerFactory<SettingsCubit>(() => SettingsCubit(sl()))
    ..registerFactory<NewBranchCubit>(() => NewBranchCubit(sl()))
    ..registerLazySingleton<OfferRepository>(
      () => OfferRepositoryImpl(
        FakeOfferDataSource(
          clock: now,
          bundle: DiskAssetBundle(),
          latency: Duration.zero,
        ),
      ),
    )
    ..registerLazySingleton<OffersCubit>(() => OffersCubit(sl(), sl(), sl()))
    ..registerFactory<AdsCubit>(() => AdsCubit(sl(), sl()));
}
