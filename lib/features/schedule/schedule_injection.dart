import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/cubit/schedule_cubit.dart';

void registerScheduleDependencies(GetIt sl) {
  // One per session: the chosen doctor and date survive tab switches.
  sl.registerLazySingleton<ScheduleCubit>(
    () => ScheduleCubit(sl(), sl(), sl(), canCloseWithoutBooking: false),
  );
}
