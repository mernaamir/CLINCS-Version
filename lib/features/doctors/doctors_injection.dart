import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/delete_doctor/cubit/delete_doctor_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_cubit.dart';

void registerDoctorsDependencies(GetIt sl) {
  sl
    // One per session: the catalogue and the open specialities survive
    // leaving the page.
    ..registerLazySingleton<DoctorsCubit>(() => DoctorsCubit(sl()))
    ..registerFactory<DeleteDoctorCubit>(() => DeleteDoctorCubit(sl(), sl()))
    // Keeps the chosen doctor while the clinic moves around the app.
    ..registerLazySingleton<TimesCubit>(() => TimesCubit(sl(), sl(), sl()));
}
