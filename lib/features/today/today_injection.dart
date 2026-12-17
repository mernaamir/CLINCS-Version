import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

void registerTodayDependencies(GetIt sl) {
  // Shared by Today, Attendance and the tab counts (R63).
  sl.registerLazySingleton<TodayCubit>(() => TodayCubit(sl(), sl(), sl()));
}
