import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// The branches API. Throws `ApiException`; the repository maps it.
abstract interface class BranchRemoteDataSource {
  Future<ClinicBranches> load();

  Future<Branch> publish(String branchId);

  Future<Branch> requestFreeze(String branchId);

  Future<Branch> cancelFreeze(String branchId);

  Future<Branch> requestDelete(String branchId);

  Future<Branch> cancelDelete(String branchId);

  Future<ClinicBranches> renameClinic(LocalizedName name);

  Future<String> createBranch(BranchProfile profile);

  Future<Branch> sendForReview(String branchId);

  Future<Branch> requestUnfreeze(String branchId);

  Future<Branch> cancelUnfreeze(String branchId);

  Future<Branch> requestRestore(String branchId);

  Future<Branch> cancelRestore(String branchId);

  /// Saves «طوارئ ٢٤/٧» as a draft (R57).
  Future<Branch> setEmergency(String branchId, {required bool on});
}
