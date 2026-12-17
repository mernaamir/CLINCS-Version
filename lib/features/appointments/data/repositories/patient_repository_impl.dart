import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/patient_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/patient.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/patient_repository.dart';

final class PatientRepositoryImpl implements PatientRepository {
  const PatientRepositoryImpl(this._remote);

  final PatientRemoteDataSource _remote;

  @override
  Future<Result<List<Patient>>> patients(
    String branchId, {
    bool refresh = false,
  }) => guard(() => _remote.patients(branchId, refresh: refresh));
}
