import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/cubit/patients_cubit.dart';

void registerPatientsDependencies(GetIt sl) {
  // One per session: the list and the search survive tab switches.
  sl.registerLazySingleton<PatientsCubit>(() => PatientsCubit(sl()));
}
