import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/branches/data/datasources/branch_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/domain/repositories/branch_repository.dart';

final class BranchRepositoryImpl implements BranchRepository {
  const BranchRepositoryImpl(this._remote);

  final BranchRemoteDataSource _remote;

  @override
  Future<Result<ClinicBranches>> load() => guard(_remote.load);

  @override
  Future<Result<Branch>> publish(String branchId) =>
      guard(() => _remote.publish(branchId));

  @override
  Future<Result<Branch>> requestFreeze(String branchId) =>
      guard(() => _remote.requestFreeze(branchId));

  @override
  Future<Result<Branch>> cancelFreeze(String branchId) =>
      guard(() => _remote.cancelFreeze(branchId));

  @override
  Future<Result<Branch>> requestDelete(String branchId) =>
      guard(() => _remote.requestDelete(branchId));

  @override
  Future<Result<Branch>> cancelDelete(String branchId) =>
      guard(() => _remote.cancelDelete(branchId));

  @override
  Future<Result<ClinicBranches>> renameClinic(LocalizedName name) =>
      guard(() => _remote.renameClinic(name));

  @override
  Future<Result<String>> createBranch(BranchProfile profile) =>
      guard(() => _remote.createBranch(profile));

  @override
  Future<Result<Branch>> sendForReview(String branchId) =>
      guard(() => _remote.sendForReview(branchId));

  @override
  Future<Result<Branch>> requestUnfreeze(String branchId) =>
      guard(() => _remote.requestUnfreeze(branchId));

  @override
  Future<Result<Branch>> cancelUnfreeze(String branchId) =>
      guard(() => _remote.cancelUnfreeze(branchId));

  @override
  Future<Result<Branch>> requestRestore(String branchId) =>
      guard(() => _remote.requestRestore(branchId));

  @override
  Future<Result<Branch>> cancelRestore(String branchId) =>
      guard(() => _remote.cancelRestore(branchId));

  @override
  Future<Result<Branch>> setEmergency(String branchId, {required bool on}) =>
      guard(() => _remote.setEmergency(branchId, on: on));
}
