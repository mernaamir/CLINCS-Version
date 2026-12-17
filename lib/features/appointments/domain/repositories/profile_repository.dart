import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';

/// «ملف العيادة» for one branch (R27, R47, R51, R77). A save is a draft
/// that reaches patients after «حدّث وانشر».
abstract interface class ProfileRepository {
  Future<Result<ProfileData>> profile(String branchId, {bool refresh = false});

  /// The admin's lists and the account's logo with an empty profile, for a
  /// branch that does not exist yet (R37), from `/bootstrap`
  /// (docs/api/profile.md).
  Future<Result<ProfileData>> blank();

  /// The server accepted the upload. A null value means its preview could
  /// not be read yet.
  Future<Result<ProfileData?>> uploadPhoto(
    String branchId,
    ProfilePhotoKind kind,
    ImageUpload image,
  );

  /// A 422 names the failing fields (`ProfileField`, `ProfileGap`); a map
  /// link the server can't place is `mapsUrl: unresolved` (R47).
  ///
  /// [requireHours] is false for a new branch's first save, which leaves
  /// the hours to «ملف العيادة». ASSUMPTION(api): the server accepts that
  /// for a branch not sent for review yet (docs/api/profile.md).
  /// [saveDetails] is false when the draft was just created with these fields.
  Future<Result<BranchProfile>> save(
    String branchId,
    BranchProfile profile, {
    bool requireHours = true,
    bool saveDetails = true,
    BranchProfile? originalMedia,
  });
}
