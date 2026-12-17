import 'package:urclinic_clinic_app/features/emergency/data/datasources/emergency_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/entities/emergency_request.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/unconnected_operation.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

final class BootstrapEmergencyDataSource implements EmergencyRemoteDataSource {
  const BootstrapEmergencyDataSource(this._workspace);

  final WorkspaceRemoteDataSource _workspace;

  @override
  Future<List<EmergencyRequest>> today(String branchId) async {
    // Bootstrap documents emergency items as opaque objects.
    if ((await _workspace.load()).hasEmergencies) unconnectedOperation();
    return const [];
  }

  @override
  Future<EmergencyRequest> setStatus(String id, EmergencyStatus status) async =>
      unconnectedOperation();
}
