import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/clinic_workspace.dart';

abstract interface class WorkspaceRepository {
  Future<Result<ClinicWorkspace>> load({bool refresh = false});

  void clear();
}
