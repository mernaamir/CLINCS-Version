import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';

void registerProfileDependencies(GetIt sl) {
  // One per session: a refused «حدّث وانشر» fills its missing list.
  sl.registerLazySingleton<ProfileCubit>(() => ProfileCubit(sl(), sl()));
}
