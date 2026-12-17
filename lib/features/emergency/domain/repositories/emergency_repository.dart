import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/entities/emergency_request.dart';

abstract interface class EmergencyRepository {
  /// Today's requests for the branch, newest first (R56: no past days).
  Future<Result<List<EmergencyRequest>>> today(String branchId);

  /// Arrived, not arrived, or back to new (undo). Saved at once (R71).
  Future<Result<EmergencyRequest>> setStatus(
    String requestId,
    EmergencyStatus status,
  );
}
