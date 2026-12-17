import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/new_branch/presentation/cubit/new_branch_cubit.dart';

void registerNewBranchDependencies(GetIt sl) {
  sl.registerFactory<NewBranchCubit>(() => NewBranchCubit(sl()));
}
