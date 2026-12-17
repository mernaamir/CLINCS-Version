import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';

abstract interface class ProfileRemoteDataSource {
  Future<ProfileData> profile(String branchId, {bool refresh = false});

  Future<ProfileData> blank();

  Future<void> uploadPhoto(
    String branchId,
    ProfilePhotoKind kind,
    ImageUpload image,
  );

  Future<BranchProfile> save(
    String branchId,
    BranchProfile profile, {
    bool requireHours = true,
    bool saveDetails = true,
    BranchProfile? originalMedia,
  });
}
