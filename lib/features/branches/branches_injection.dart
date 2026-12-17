import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/branches/data/datasources/branch_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/data/repositories/branch_repository_impl.dart';
import 'package:urclinic_clinic_app/features/branches/domain/repositories/branch_repository.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_branch_data_source.dart';

void registerBranchDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<BranchRemoteDataSource>(
      () => ApiBranchDataSource(sl(), sl(), sl(), sl()),
    )
    ..registerLazySingleton<BranchRepository>(() => BranchRepositoryImpl(sl()))
    // Shared by the header, the tabs and every page, like the session.
    ..registerLazySingleton<BranchCubit>(() => BranchCubit(sl()));
}
