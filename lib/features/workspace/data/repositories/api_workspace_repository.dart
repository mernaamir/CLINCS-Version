import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/clinic_workspace.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/repositories/workspace_repository.dart';

final class ApiWorkspaceRepository implements WorkspaceRepository {
  const ApiWorkspaceRepository(this._remote);

  final WorkspaceRemoteDataSource _remote;

  @override
  Future<Result<ClinicWorkspace>> load({bool refresh = false}) =>
      guard(() => _remote.load(refresh: refresh));

  @override
  void clear() => _remote.clear();
}
