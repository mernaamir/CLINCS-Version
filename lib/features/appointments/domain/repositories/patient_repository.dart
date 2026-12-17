import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/patient.dart';

/// The read-only directory of patients who booked at the branch (R58).
abstract interface class PatientRepository {
  /// Sorted by name; one entry per actual patient or dependant.
  /// [refresh] re-reads the workspace from the server.
  Future<Result<List<Patient>>> patients(
    String branchId, {
    bool refresh = false,
  });
}
