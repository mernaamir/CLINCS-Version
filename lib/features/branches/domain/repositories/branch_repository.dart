import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// The clinic's branches and the requests the status bar sends.
abstract interface class BranchRepository {
  Future<Result<ClinicBranches>> load();

  /// "Publish" for an approved branch, "Update and publish" for saved
  /// changes.
  Future<Result<Branch>> publish(String branchId);

  /// «طلب تجميد الفرع» (R44): `409 request_pending` while one is open.
  Future<Result<Branch>> requestFreeze(String branchId);

  Future<Result<Branch>> cancelFreeze(String branchId);

  /// «أرسل طلب الحذف» (R41, R52): the branch works until the admin agrees.
  Future<Result<Branch>> requestDelete(String branchId);

  /// «إلغاء الطلب»: while it is open and after approval, until the last
  /// visit (R41).
  Future<Result<Branch>> cancelDelete(String branchId);

  /// «حفظ اسم العيادة»: the bilingual name on every branch's header (R35).
  /// Every branch that is not deleted then has changes to publish.
  Future<Result<ClinicBranches>> renameClinic(LocalizedName name);

  /// Creates a draft from its profile and returns its id (R37).
  Future<Result<String>> createBranch(BranchProfile profile);

  /// «إرسال للمراجعة» (R37). `422 branch_incomplete` names what is
  /// missing.
  Future<Result<Branch>> sendForReview(String branchId);

  Future<Result<Branch>> requestUnfreeze(String branchId);

  Future<Result<Branch>> cancelUnfreeze(String branchId);

  Future<Result<Branch>> requestRestore(String branchId);

  Future<Result<Branch>> cancelRestore(String branchId);

  /// «تفعيل الطوارئ» / «إيقاف الطوارئ»: saved at once as a draft that
  /// reaches patients after "Update and publish" (R57, R71).
  Future<Result<Branch>> setEmergency(String branchId, {required bool on});
}
