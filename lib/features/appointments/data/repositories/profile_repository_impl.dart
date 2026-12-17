import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/profile_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/profile_repository.dart';

final class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  Future<Result<ProfileData>> profile(
    String branchId, {
    bool refresh = false,
  }) => guard(() => _remote.profile(branchId, refresh: refresh));

  @override
  Future<Result<ProfileData>> blank() => guard(_remote.blank);

  @override
  Future<Result<ProfileData?>> uploadPhoto(
    String branchId,
    ProfilePhotoKind kind,
    ImageUpload image,
  ) async {
    final uploaded = await guard(
      () => _remote.uploadPhoto(branchId, kind, image),
    );
    if (uploaded case Err(:final failure)) return Err(failure);
    return switch (await profile(branchId, refresh: true)) {
      Ok(:final value) => Ok(value),
      Err() => const Ok(null),
    };
  }

  @override
  Future<Result<BranchProfile>> save(
    String branchId,
    BranchProfile profile, {
    bool requireHours = true,
    bool saveDetails = true,
    BranchProfile? originalMedia,
  }) => guard(
    () => _remote.save(
      branchId,
      profile,
      requireHours: requireHours,
      saveDetails: saveDetails,
      originalMedia: originalMedia,
    ),
  );
}
