import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/emergency/data/datasources/emergency_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/entities/emergency_request.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/repositories/emergency_repository.dart';

final class EmergencyRepositoryImpl implements EmergencyRepository {
  const EmergencyRepositoryImpl(this._remote);

  final EmergencyRemoteDataSource _remote;

  @override
  Future<Result<List<EmergencyRequest>>> today(String branchId) =>
      guard(() => _remote.today(branchId));

  @override
  Future<Result<EmergencyRequest>> setStatus(
    String requestId,
    EmergencyStatus status,
  ) => guard(() => _remote.setStatus(requestId, status));
}
