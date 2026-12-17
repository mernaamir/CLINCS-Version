import 'package:urclinic_clinic_app/features/appointments/domain/entities/patient.dart';

/// The patients API. Throws `ApiException`; the repository maps it.
abstract interface class PatientRemoteDataSource {
  Future<List<Patient>> patients(String branchId, {bool refresh = false});
}
