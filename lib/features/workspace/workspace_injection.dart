import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/repositories/api_workspace_repository.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/repositories/workspace_repository.dart';

void registerWorkspaceDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<WorkspaceRemoteDataSource>(
      () => WorkspaceRemoteDataSource(sl(), sl()),
    )
    ..registerLazySingleton<BranchWriter>(() => BranchWriter(sl(), sl()))
    ..registerLazySingleton<WorkspaceRepository>(
      () => ApiWorkspaceRepository(sl()),
    );
}
