import 'package:urclinic_clinic_app/features/emergency/domain/entities/emergency_request.dart';

/// The emergency API. Throws `ApiException`; the repository maps it.
abstract interface class EmergencyRemoteDataSource {
  Future<List<EmergencyRequest>> today(String branchId);

  Future<EmergencyRequest> setStatus(String id, EmergencyStatus status);
}
