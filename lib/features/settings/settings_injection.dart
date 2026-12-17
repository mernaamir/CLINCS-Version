import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/cubit/settings_cubit.dart';

void registerSettingsDependencies(GetIt sl) {
  sl.registerFactory<SettingsCubit>(() => SettingsCubit(sl()));
}
