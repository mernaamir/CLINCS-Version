import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_cubit.dart';

void registerAllAppointmentsDependencies(GetIt sl) {
  // One per session: the chosen day, period and filters survive tab
  // switches.
  sl.registerLazySingleton<AllAppointmentsCubit>(
    () => AllAppointmentsCubit(sl(), sl(), sl()),
  );
}
