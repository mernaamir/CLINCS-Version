import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/network/image_multipart.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/profile_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/models/profile_model.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

/// «ملف العيادة» from the `/bootstrap` snapshot, saved with the endpoints
/// of `clinic-v1.yaml` (docs/api/profile.md). The form is checked by the
/// app before anything is sent (ProfileCubit.save).
final class ApiProfileDataSource implements ProfileRemoteDataSource {
  const ApiProfileDataSource(this._workspace, this._writer);

  final WorkspaceRemoteDataSource _workspace;
  final BranchWriter _writer;

  @override
  Future<ProfileData> profile(String branchId, {bool refresh = false}) =>
      _workspace.profile(branchId, refresh: refresh);

  @override
  Future<ProfileData> blank() async => (await _workspace.load()).blankProfile;

  @override
  Future<void> uploadPhoto(
    String branchId,
    ProfilePhotoKind kind,
    ImageUpload image,
  ) async {
    try {
      await _writer.send(
        branchId,
        '/branches/$branchId/media/${kind.name}',
        method: 'POST',
        image: imageMultipart(image),
      );
    } on ApiException catch (error) {
      if (kind == ProfilePhotoKind.logo &&
          error.statusCode == 422 &&
          _hasInvalidLogoDimensions(error)) {
        throw ApiException(
          statusCode: 422,
          code: ProfileGap.logoDimensions,
          message: error.message,
          fieldCodes: error.fieldCodes,
        );
      }
      rethrow;
    }
    // The upload returns a branch revision. Bootstrap provides the media URL.
    _workspace.invalidate();
  }

  static bool _hasInvalidLogoDimensions(ApiException error) =>
      [?error.message, ...?error.fieldCodes['image']].any((value) {
        final message = value.trim().toLowerCase();
        return message == 'dimensions' ||
            message == 'invalid_dimensions' ||
            message == 'validation.dimensions' ||
            message.contains('invalid image dimensions');
      });

  /// The profile, then the insurers, then the pictures. Each request uses
  /// the last branch revision, and completed writes update the snapshot.
  // ASSUMPTION(api): Q-32, the saves are separate; one that fails leaves
  // the ones before it saved.
  @override
  Future<BranchProfile> save(
    String branchId,
    BranchProfile profile, {
    bool requireHours = true,
    bool saveDetails = true,
    BranchProfile? originalMedia,
  }) async {
    final before = (await _workspace.profile(branchId)).profile;
    final sent = ProfileModel.trimmed(profile);
    var saved = before;
    if (saveDetails && (requireHours || sent.details != before.details)) {
      final departments =
          (await _workspace.load()).departments[branchId] ?? const [];
      await _writer.send(
        branchId,
        '/branches/$branchId/profile',
        method: 'PUT',
        data: {'profile': ProfileModel.toApi(sent, departments)},
      );
      // Q-30: a map link accepted by the server is treated as resolved.
      saved = sent.copyWith(
        mapsResolved: true,
        insurerIds: before.insurerIds,
        branchImage: before.branchImage,
        clearBranchImage: before.branchImage == null,
        gallery: before.gallery,
      );
      await _cache(branchId, saved);
    }
    final insurerIds = requireHours || sent.insurerIds.isNotEmpty
        ? sent.insurerIds
        : before.insurerIds;
    if (insurerIds.length != before.insurerIds.length ||
        !insurerIds.containsAll(before.insurerIds)) {
      await _writer.send(
        branchId,
        '/branches/$branchId/insurance',
        method: 'PUT',
        data: {'ids': (insurerIds.map(int.parse).toList()..sort())},
      );
      saved = saved.copyWith(insurerIds: insurerIds);
      await _cache(branchId, saved);
    }
    if (!saveDetails) return saved;

    final visible = originalMedia ?? before;
    final removeBranchImage =
        visible.branchImage != null &&
        sent.branchImage == null &&
        visible.branchImage == before.branchImage;
    final visibleIds = visible.gallery.map((photo) => photo.id).toSet();
    final currentGallery = {
      for (final photo in before.gallery) photo.id: photo,
    };
    final withMedia = saved.copyWith(
      clearBranchImage: removeBranchImage,
      gallery: [
        for (final photo in sent.gallery) ?currentGallery[photo.id],
        for (final photo in before.gallery)
          if (!visibleIds.contains(photo.id)) photo,
      ],
    );
    if (withMedia == saved) return saved;

    try {
      if (removeBranchImage) {
        await _writer.send(
          branchId,
          '/branches/$branchId/media/branch',
          method: 'DELETE',
        );
      }
      await _saveGallery(branchId, before.gallery, withMedia.gallery);
    } on Exception {
      _workspace.invalidate();
      rethrow;
    }

    await _cache(branchId, withMedia);
    return withMedia;
  }

  Future<void> _cache(String branchId, BranchProfile saved) async {
    // ASSUMPTION(api): Q-33, the profile names the branch, and a save is a
    // change to publish.
    _workspace
      ..replaceProfile(branchId, saved)
      ..replaceBranch(
        (await _workspace.branch(
          branchId,
        )).copyWith(name: saved.name, hasChanges: true),
      );
  }

  /// Removed pictures are deleted, then the rest is put in the new order
  /// one place up at a time (`by: -1`), the only move the page makes.
  Future<void> _saveGallery(
    String branchId,
    List<MediaImage> before,
    List<MediaImage> after,
  ) async {
    final path = '/branches/$branchId/media/gallery';
    final order = [for (final image in before) image.id];
    final requested = [for (final image in after) image.id];
    for (final id in List.of(order)) {
      if (requested.contains(id)) continue;
      await _writer.send(
        branchId,
        path,
        method: 'DELETE',
        data: {'photoId': int.parse(id)},
      );
      order.remove(id);
    }
    final wanted = requested.where(order.contains).toList();
    for (final (to, id) in wanted.indexed) {
      for (var at = order.indexOf(id); at > to; at--) {
        await _writer.send(
          branchId,
          path,
          method: 'POST',
          data: {'photoId': int.parse(id), 'by': -1},
        );
        order
          ..removeAt(at)
          ..insert(at - 1, id);
      }
    }
  }
}
