import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/profile_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_state.dart';

typedef CreateDraftBranch =
    Future<Result<Branch>> Function(
      BranchProfile profile, {
      String? createdId,
      void Function(String id)? onCreated,
    });

/// «ملف العيادة» for the selected branch (R4, R27, R47, R48, R51, R77):
/// the form is edited here and saved by «حفظ» as a draft. One per
/// session, so a refused «حدّث وانشر» can list what is missing.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._profiles, this._catalogue) : super(const ProfileState());

  final ProfileRepository _profiles;
  final CatalogueRepository _catalogue;
  ({String id, BranchProfile details})? _createdDraft;

  /// [requireHours] is false for a new branch the clinic is still
  /// filling in (canvas NewBranch).
  Future<void> load(String? branchId, {bool requireHours = true}) async {
    if (branchId == null) {
      emit(const ProfileState());
      return;
    }
    emit(
      ProfileState(
        branchId: branchId,
        generation: state.generation + 1,
        revision: state.revision,
        drafts: state.drafts,
        requireHours: requireHours,
      ),
    );
    await _fetch(branchId);
  }

  /// A branch that does not exist yet: the form starts empty and the
  /// branch is created by the first [save] (R37).
  Future<void> startNew() async {
    _createdDraft = null;
    emit(
      ProfileState(
        generation: state.generation + 1,
        revision: state.revision,
        drafts: state.drafts,
        requireHours: false,
      ),
    );
    await _fetchBlank();
  }

  Future<void> retry() => state.branchId == null
      ? startNew()
      : load(state.branchId, requireHours: state.requireHours);

  void reset() {
    _createdDraft = null;
    emit(const ProfileState());
  }

  /// The catalogue changed: does the branch still have a speciality?
  Future<void> refresh() async {
    final branchId = state.branchId;
    if (branchId == null || state.status != LoadStatus.ready) return;
    final hasSpeciality = await _hasSpeciality(branchId);
    if (isClosed || state.branchId != branchId || hasSpeciality == null) {
      return;
    }
    emit(state.copyWith(hasSpeciality: hasSpeciality));
  }

  /// Leaving the page drops what was not saved.
  void discard() {
    if (state.saving || (!state.dirty && !state.showErrors)) return;
    emit(
      state.copyWith(
        form: state.saved,
        showErrors: false,
        serverGaps: _without(ProfileField.form),
        generation: state.generation + 1,
      ),
    );
  }

  /// «حدّث وانشر» was refused with these field codes (R48, R62).
  void showMissing(Map<String, List<String>> fieldCodes) =>
      emit(state.copyWith(publishTried: true, serverGaps: fieldCodes));

  void setText(String field, String value) {
    final form = state.form;
    final next = switch (field) {
      ProfileField.nameAr => form.copyWith(
        name: LocalizedName(ar: value, en: form.name.en),
      ),
      ProfileField.nameEn => form.copyWith(
        name: LocalizedName(ar: form.name.ar, en: value),
      ),
      ProfileField.addressAr => form.copyWith(
        address: LocalizedName(ar: value, en: form.address.en),
      ),
      ProfileField.addressEn => form.copyWith(
        address: LocalizedName(ar: form.address.ar, en: value),
      ),
      ProfileField.phone => form.copyWith(phone: value),
      // Another link has to be placed again by the server (R47).
      ProfileField.mapsUrl => form.copyWith(
        mapsUrl: value,
        mapsResolved:
            value.trim() == state.saved.mapsUrl.trim() &&
            state.saved.mapsResolved,
      ),
      _ => form,
    };
    _edit(next, field);
  }

  /// R4: the area belongs to the governorate, so another one clears it.
  void setGovernorate(String id) {
    final governorate = _governorate(id);
    final keep =
        governorate?.areas.any((a) => a.id == state.form.areaId) ?? false;
    _edit(
      state.form.copyWith(governorateId: id, clearArea: !keep),
      ProfileField.governorate,
    );
  }

  void setArea(String id) =>
      _edit(state.form.copyWith(areaId: id), ProfileField.area);

  void addPeriod(int day, Period period) =>
      _setDay(day, [...state.form.hours[day], period]);

  void replacePeriod(int day, int index, Period period) => _setDay(day, [
    for (final (i, p) in state.form.hours[day].indexed) i == index ? period : p,
  ]);

  void removePeriod(int day, int index) => _setDay(day, [
    for (final (i, p) in state.form.hours[day].indexed)
      if (i != index) p,
  ]);

  void closeDay(int day) => _setDay(day, const []);

  void toggleInsurer(String id) {
    final ids = {...state.form.insurerIds};
    if (!ids.remove(id)) ids.add(id);
    _edit(state.form.copyWith(insurerIds: ids), null);
  }

  Future<Result<bool>> uploadPhoto(
    ProfilePhotoKind kind,
    ImageUpload image,
  ) async {
    final branchId = state.branchId;
    if (branchId == null || state.data == null) {
      return const Err(NotFoundFailure());
    }
    if (state.saving || state.mediaBusy) {
      return const Err(ConflictFailure());
    }
    emit(state.copyWith(uploadingPhoto: kind));
    final result = await _profiles.uploadPhoto(branchId, kind, image);
    if (isClosed ||
        state.branchId != branchId ||
        state.uploadingPhoto != kind) {
      return const Ok(false);
    }
    if (result case Err(:final failure)) {
      emit(state.copyWith(clearUpload: true));
      return Err(failure);
    }
    final fresh = (result as Ok<ProfileData?>).value;
    final visible = fresh != null && _mergePhoto(kind, fresh);
    emit(
      state.copyWith(
        clearUpload: true,
        pendingPhotos: visible
            ? state.pendingPhotos.difference({kind})
            : {...state.pendingPhotos, kind},
        drafts: state.drafts + 1,
      ),
    );
    return Ok(visible);
  }

  Future<Result<bool>> refreshPhotos() async {
    final branchId = state.branchId;
    if (branchId == null || state.saving || state.mediaBusy) {
      return const Err(ConflictFailure());
    }
    emit(state.copyWith(refreshingPhotos: true));
    final result = await _profiles.profile(branchId, refresh: true);
    if (isClosed || state.branchId != branchId || !state.refreshingPhotos) {
      return const Ok(false);
    }
    final pending = {...state.pendingPhotos};
    if (result case Ok(:final value)) {
      pending.removeWhere((kind) => _mergePhoto(kind, value));
    }
    emit(state.copyWith(refreshingPhotos: false, pendingPhotos: pending));
    return switch (result) {
      Err(:final failure) => Err(failure),
      Ok() => Ok(pending.isEmpty),
    };
  }

  bool _mergePhoto(ProfilePhotoKind kind, ProfileData fresh) {
    final before = state.saved;
    final form = state.form;
    switch (kind) {
      case ProfilePhotoKind.logo:
        final logo = fresh.branchLogo;
        if (logo == null) return false;
        emit(
          state.copyWith(
            data: state.data!.copyWith(branchLogo: logo),
            serverGaps: _without([ProfileField.logo]),
          ),
        );
      case ProfilePhotoKind.branch:
        final photo = fresh.profile.branchImage;
        if (photo == null) return false;
        _setMedia(
          saved: before.copyWith(branchImage: photo),
          form: form.copyWith(branchImage: photo),
        );
      case ProfilePhotoKind.gallery:
        final previousIds = before.gallery.map((photo) => photo.id).toSet();
        final gallery = fresh.profile.gallery;
        final added = gallery.where((photo) => !previousIds.contains(photo.id));
        if (added.isEmpty) return false;
        final current = {for (final photo in gallery) photo.id: photo};
        _setMedia(
          saved: before.copyWith(gallery: gallery),
          form: form.copyWith(
            gallery: [
              for (final photo in form.gallery) ?current[photo.id],
              ...added,
            ],
          ),
        );
    }
    return true;
  }

  void _setMedia({required BranchProfile saved, required BranchProfile form}) =>
      emit(
        state.copyWith(
          data: state.data!.copyWith(profile: saved),
          form: form,
        ),
      );

  void removeBranchImage() =>
      _edit(state.form.copyWith(clearBranchImage: true), null);

  /// Moves a gallery picture one place up (-1) or down (+1).
  void moveImage(int index, int by) {
    final gallery = [...state.form.gallery];
    final to = index + by;
    if (to < 0 || to >= gallery.length) return;
    gallery.insert(to, gallery.removeAt(index));
    _edit(state.form.copyWith(gallery: gallery), null);
  }

  void removeImage(int index) => _edit(
    state.form.copyWith(gallery: [...state.form.gallery]..removeAt(index)),
    null,
  );

  /// «حفظ»: null once saved. A form that can't save marks its fields and
  /// returns a [ValidationFailure] without calling the server.
  ///
  /// Remembers the created draft before reloading it or saving insurance.
  Future<Failure?> save({CreateDraftBranch? create}) async {
    var branchId = state.branchId;
    if (state.saving ||
        state.mediaBusy ||
        (branchId == null && create == null)) {
      return null;
    }
    final form = branchId == null
        ? state.form.copyWith(hours: closedWeek)
        : state.form;
    final generation = state.generation;
    final requireHours = state.requireHours;
    bool current() =>
        !isClosed && state.generation == generation && state.saving;
    final gaps = saveGaps(form, requireHours: requireHours);
    if (gaps.isNotEmpty) {
      emit(state.copyWith(showErrors: true));
      return ValidationFailure(code: 'profile_invalid', fieldCodes: gaps);
    }
    emit(state.copyWith(saving: true));
    if (branchId == null) {
      final result = await create!(
        form,
        createdId: _createdDraft?.id,
        onCreated: (id) {
          if (current()) {
            _createdDraft = (id: id, details: form.details);
          }
        },
      );
      if (!current()) return null;
      switch (result) {
        case Ok(:final value):
          branchId = value.id;
          emit(state.copyWith(branchId: branchId));
        case Err(:final failure):
          return _saveFailed(failure);
      }
    }
    final draft = _createdDraft;
    final result = await _profiles.save(
      branchId,
      form,
      requireHours: requireHours,
      originalMedia: state.saved,
      saveDetails:
          draft == null ||
          draft.id != branchId ||
          draft.details != form.details,
    );
    if (!current() || state.branchId != branchId) return null;
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            saving: false,
            data: state.data!.copyWith(profile: value),
            form: value,
            showErrors: false,
            serverGaps: _without(ProfileField.form),
            generation: state.generation + 1,
            revision: state.revision + 1,
            drafts: state.drafts + 1,
          ),
        );
        return null;
      case Err(:final failure):
        return _saveFailed(failure);
    }
  }

  Failure _saveFailed(Failure failure) {
    final fields = _formFailure(failure);
    emit(
      state.copyWith(
        saving: false,
        showErrors: fields != null,
        serverGaps: fields == null
            ? null
            : {...state.serverGaps, ...fields.fieldCodes},
      ),
    );
    return fields ?? _general(failure);
  }

  /// A refusal that names a field of the form.
  static ValidationFailure? _formFailure(Failure failure) =>
      failure is ValidationFailure &&
          failure.fieldCodes.keys.any(ProfileField.form.contains)
      ? failure
      : null;

  /// A refusal the form can't point at is shown as a message: the app
  /// checks every field before it calls the server.
  // ASSUMPTION(api): Q-34, the server names the form's fields as we do.
  static Failure _general(Failure failure) => failure is ValidationFailure
      ? ServerFailure(
          statusCode: 422,
          code: failure.code,
          serverMessage: failure.serverMessage,
        )
      : failure;

  Governorate? _governorate(String? id) {
    for (final g in state.data?.governorates ?? const <Governorate>[]) {
      if (g.id == id) return g;
    }
    return null;
  }

  void _setDay(int day, List<Period> periods) => _edit(
    state.form.copyWith(
      hours: [
        for (final (i, d) in state.form.hours.indexed) i == day ? periods : d,
      ],
    ),
    ProfileField.hours,
  );

  /// The edited field's server code no longer applies.
  void _edit(BranchProfile form, String? field) => emit(
    state.copyWith(
      form: form,
      serverGaps: field == null ? null : _without([field]),
    ),
  );

  Map<String, List<String>> _without(List<String> fields) => {
    for (final e in state.serverGaps.entries)
      if (!fields.contains(e.key)) e.key: e.value,
  };

  Future<bool?> _hasSpeciality(String branchId) async =>
      switch (await _catalogue.catalogue(branchId)) {
        Ok(:final value) => value.specialities.isNotEmpty,
        Err() => null,
      };

  Future<void> _fetchBlank() async {
    switch (await _profiles.blank()) {
      case Ok(:final value):
        if (isClosed || state.branchId != null) return;
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            data: value,
            form: value.profile,
            generation: state.generation + 1,
          ),
        );
      case Err(:final failure):
        if (isClosed) return;
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> _fetch(String branchId) async {
    final results = await (
      _profiles.profile(branchId),
      _hasSpeciality(branchId),
    ).wait;
    if (isClosed || state.branchId != branchId) return;
    switch (results.$1) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            data: value,
            form: value.profile,
            hasSpeciality: results.$2 ?? true,
            generation: state.generation + 1,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }
}
