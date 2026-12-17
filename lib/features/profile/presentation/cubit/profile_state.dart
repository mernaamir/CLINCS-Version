import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';

final class ProfileState extends Equatable {
  const ProfileState({
    this.status = LoadStatus.loading,
    this.branchId,
    this.data,
    this.form = const BranchProfile(),
    this.hasSpeciality = true,
    this.showErrors = false,
    this.publishTried = false,
    this.serverGaps = const {},
    this.saving = false,
    this.uploadingPhoto,
    this.pendingPhotos = const {},
    this.refreshingPhotos = false,
    this.failure,
    this.generation = 0,
    this.revision = 0,
    this.drafts = 0,
    this.requireHours = true,
  });

  /// The missing items, top to bottom, after the form's fields.
  static const _after = [
    ProfileField.logo,
    ProfileField.specialities,
    ProfileField.doctors,
  ];

  /// What the app checks itself; anything else comes from the server only.
  static const _known = {...ProfileField.form, ProfileField.logo};

  final LoadStatus status;
  final String? branchId;

  /// As saved, with the lists the form picks from.
  final ProfileData? data;

  /// The form as the clinic is editing it.
  final BranchProfile form;

  /// The branch has a speciality (R48): read from the catalogue.
  final bool hasSpeciality;

  /// «حفظ» was tapped on a form that can't save: mark the fields in red.
  final bool showErrors;

  /// «حدّث وانشر» was refused: list what is missing on top (R48, R62).
  final bool publishTried;

  /// The field codes of the last 422, until the field is edited.
  final Map<String, List<String>> serverGaps;
  final bool saving;
  final ProfilePhotoKind? uploadingPhoto;
  final Set<ProfilePhotoKind> pendingPhotos;
  final bool refreshingPhotos;
  final Failure? failure;

  bool get mediaBusy => uploadingPhoto != null || refreshingPhotos;

  /// Goes up when the saved profile replaces the form, so the page
  /// rebuilds its text fields.
  final int generation;

  /// Goes up after each save.
  final int revision;

  /// Goes up after each save: a draft until «حدّث وانشر» (R71).
  final int drafts;

  /// False on a new branch, whose first save leaves the hours to «ملف
  /// العيادة».
  final bool requireHours;

  BranchProfile get saved => data?.profile ?? const BranchProfile();

  bool get dirty => form != saved;

  /// Field → codes, as the page marks them: nothing until a save or a
  /// publish was refused; then they follow the form as it changes.
  Map<String, List<String>> get gaps {
    if (publishTried) {
      final client = publishGaps(
        form,
        hasLogo: data?.logo != null,
        hasSpeciality: hasSpeciality,
      );
      final extra = {
        for (final e in serverGaps.entries)
          if (!_known.contains(e.key) && e.key != ProfileField.specialities)
            e.key: e.value,
      };
      return _ordered({...extra, ...client});
    }
    if (showErrors) {
      return _ordered({
        ...serverGaps,
        ...saveGaps(form, requireHours: requireHours),
      });
    }
    return const {};
  }

  /// The missing list on top: only after a refused publish (R48).
  List<String> get missing => publishTried ? gaps.keys.toList() : const [];

  String? gapFor(String field) => gaps[field]?.firstOrNull;

  Map<String, List<String>> _ordered(Map<String, List<String>> gaps) => {
    for (final f in [...ProfileField.form, ..._after]) f: ?gaps[f],
    for (final e in gaps.entries)
      if (!ProfileField.form.contains(e.key) && !_after.contains(e.key))
        e.key: e.value,
  };

  ProfileState copyWith({
    LoadStatus? status,
    String? branchId,
    ProfileData? data,
    BranchProfile? form,
    bool? hasSpeciality,
    bool? showErrors,
    bool? publishTried,
    Map<String, List<String>>? serverGaps,
    bool? saving,
    ProfilePhotoKind? uploadingPhoto,
    bool clearUpload = false,
    Set<ProfilePhotoKind>? pendingPhotos,
    bool? refreshingPhotos,
    Failure? failure,
    int? generation,
    int? revision,
    int? drafts,
  }) => ProfileState(
    status: status ?? this.status,
    branchId: branchId ?? this.branchId,
    data: data ?? this.data,
    form: form ?? this.form,
    hasSpeciality: hasSpeciality ?? this.hasSpeciality,
    showErrors: showErrors ?? this.showErrors,
    publishTried: publishTried ?? this.publishTried,
    serverGaps: serverGaps ?? this.serverGaps,
    saving: saving ?? this.saving,
    uploadingPhoto: clearUpload ? null : uploadingPhoto ?? this.uploadingPhoto,
    pendingPhotos: pendingPhotos ?? this.pendingPhotos,
    refreshingPhotos: refreshingPhotos ?? this.refreshingPhotos,
    failure: failure ?? this.failure,
    generation: generation ?? this.generation,
    revision: revision ?? this.revision,
    drafts: drafts ?? this.drafts,
    requireHours: requireHours,
  );

  @override
  List<Object?> get props => [
    status,
    branchId,
    data,
    form,
    hasSpeciality,
    showErrors,
    publishTried,
    serverGaps,
    saving,
    uploadingPhoto,
    pendingPhotos,
    refreshingPhotos,
    failure,
    generation,
    revision,
    drafts,
    requireHours,
  ];
}
