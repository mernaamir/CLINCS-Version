import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/week_guard.dart';

/// «ملف الطبيب» (R24, R26, CM-DOC-03…07): one editor for the profile,
/// the services per speciality and the weekly starts, saved together.
class DoctorFormCubit extends Cubit<DoctorFormState> implements WeekEditing {
  DoctorFormCubit(
    this._repository, {
    required this.branchId,
    required DoctorFormState initial,
  }) : super(initial);

  /// A new doctor in [specialityId] (R23: the speciality comes first).
  factory DoctorFormCubit.create(
    CatalogueRepository repository, {
    required String branchId,
    required Catalogue catalogue,
    required String specialityId,
  }) => DoctorFormCubit(
    repository,
    branchId: branchId,
    initial: DoctorFormState(
      id: '',
      specialities: catalogue.specialities,
      memberships: [Membership(specialityId: specialityId)],
    ),
  );

  /// An existing doctor; [load] then reads their booked starts.
  factory DoctorFormCubit.edit(
    CatalogueRepository repository, {
    required String branchId,
    required Catalogue catalogue,
    required DoctorProfile doctor,
  }) => DoctorFormCubit(
    repository,
    branchId: branchId,
    initial: DoctorFormState(
      id: doctor.id,
      specialities: catalogue.specialities,
      fields: {
        DoctorField.nameAr: doctor.name.ar,
        DoctorField.nameEn: doctor.name.en,
        DoctorField.titleAr: doctor.title.ar,
        DoctorField.titleEn: doctor.title.en,
        DoctorField.bioAr: doctor.bio.ar,
        DoctorField.bioEn: doctor.bio.en,
      },
      gender: doctor.gender,
      instagram: doctor.instagram,
      certificates: [
        for (final (i, c) in doctor.certificates.indexed)
          CertificateDraft(id: i, ar: c.ar, en: c.en),
      ],
      memberships: doctor.memberships,
      week: doctor.week,
      photoUrl: doctor.photoUrl,
    ),
  );

  final CatalogueRepository _repository;
  final String branchId;
  String? _savedId;
  DoctorProfile? _savedProfile;

  /// Reads the booked starts of an existing doctor (they can't change).
  Future<void> load() async {
    if (state.isNew) return;
    final result = await _repository.upcoming(branchId, state.id);
    if (isClosed) return;
    if (result case Ok(:final value)) {
      emit(state.copyWith(guard: WeekGuard(value)));
    }
  }

  void selectPhoto(ImageUpload image) {
    if (!state.saving) emit(state.copyWith(selectedPhoto: image));
  }

  WeekGuard get _guard => state.guard ?? WeekGuard.none;

  void setField(DoctorField field, String value) =>
      emit(state.copyWith(fields: {...state.fields, field: value}));

  void setGender(Gender gender) => emit(state.copyWith(gender: gender));

  void setInstagram(String value) => emit(state.copyWith(instagram: value));

  void toggleService(String specialityId, String serviceId) => emit(
    state.copyWith(
      memberships: [
        for (final m in state.memberships)
          m.specialityId == specialityId
              ? Membership(
                  specialityId: specialityId,
                  serviceIds: m.serviceIds.contains(serviceId)
                      ? [
                          for (final id in m.serviceIds)
                            if (id != serviceId) id,
                        ]
                      : [...m.serviceIds, serviceId],
                )
              : m,
      ],
    ),
  );

  // ---- Certificates (R26)

  void addCertificate() => emit(
    state.copyWith(
      certificates: [
        ...state.certificates,
        CertificateDraft(
          id: state.certificates.fold(-1, (m, c) => c.id > m ? c.id : m) + 1,
          open: true,
        ),
      ],
    ),
  );

  void setCertificate(int index, {String? ar, String? en}) => emit(
    state.copyWith(
      certificates: [
        for (var i = 0; i < state.certificates.length; i++)
          i == index
              ? state.certificates[i].copyWith(ar: ar, en: en)
              : state.certificates[i],
      ],
    ),
  );

  /// «إضافة» under a certificate's fields: closes it once both names are
  /// there, else shows what is missing.
  void confirmCertificate(int index) {
    final c = state.certificates[index];
    if (!c.isComplete) {
      emit(state.copyWith(checked: {...state.checked, index}));
      return;
    }
    emit(
      state.copyWith(
        certificates: [
          for (var i = 0; i < state.certificates.length; i++)
            i == index ? c.copyWith(open: false) : state.certificates[i],
        ],
      ),
    );
  }

  void removeCertificate(int index) => emit(
    state.copyWith(
      certificates: [
        for (var i = 0; i < state.certificates.length; i++)
          if (i != index) state.certificates[i],
      ],
      checked: {
        for (final i in state.checked)
          if (i < index) i else if (i > index) i - 1,
      },
    ),
  );

  // ---- Weekly starts (R21)

  @override
  bool isBooked(int day, int minute) => _guard.isBooked(day, minute);

  @override
  WeekRefusal? setWorking(int day, {required bool working}) {
    if (!working && _guard.dayHasBookings(day)) return WeekRefusal.booked;
    emit(state.copyWith(week: state.week.setWorking(day, working: working)));
    return null;
  }

  @override
  void addStart(int day, int minute) =>
      emit(state.copyWith(week: state.week.addStart(day, minute)));

  @override
  WeekRefusal? replaceStart(int day, int from, int to) {
    if (_guard.isBooked(day, from)) return WeekRefusal.booked;
    emit(state.copyWith(week: state.week.replaceStart(day, from, to)));
    return null;
  }

  @override
  WeekRefusal? removeStart(int day, int minute) {
    if (_guard.isBooked(day, minute)) return WeekRefusal.booked;
    emit(state.copyWith(week: state.week.removeStart(day, minute)));
    return null;
  }

  @override
  WeekRefusal? copySunday() {
    if (_guard.copyLosesBooking(state.week)) return WeekRefusal.bookedCopy;
    emit(state.copyWith(week: state.week.copySunday()));
    return null;
  }

  // ---- Save (CM-DOC-04)

  /// Saves the profile and the starts together. Returns the saved doctor,
  /// or null when the form is blocked or the save failed (the state says
  /// which).
  Future<DoctorProfile?> save() async {
    if (state.saving) return null;
    if (state.block != null) {
      emit(state.copyWith(showErrors: true));
      return null;
    }
    emit(state.copyWith(showErrors: true, saving: true));
    String t(DoctorField f) => state.field(f).trim();
    final doctor = DoctorProfile(
      id: _savedId ?? state.id,
      name: LocalizedName(ar: t(DoctorField.nameAr), en: t(DoctorField.nameEn)),
      gender: state.gender,
      title: LocalizedName(
        ar: t(DoctorField.titleAr),
        en: t(DoctorField.titleEn),
      ),
      bio: LocalizedName(ar: t(DoctorField.bioAr), en: t(DoctorField.bioEn)),
      instagram: state.instagram.trim(),
      certificates: [
        for (final c in state.certificates)
          if (c.isComplete) LocalizedName(ar: c.ar.trim(), en: c.en.trim()),
      ],
      memberships: state.memberships,
      week: state.week,
      photoUrl: state.photoUrl,
    );
    if (doctor != _savedProfile) {
      final result = await _repository.saveDoctor(
        branchId,
        doctor,
        onProfileSaved: (id) => _savedId = id,
      );
      if (isClosed) return null;
      if (result case Err(:final failure)) {
        emit(state.copyWith(saving: false, failure: failure));
        return null;
      }
      _savedProfile = (result as Ok<DoctorProfile>).value;
    }
    final saved = _savedProfile!;
    final photo = state.selectedPhoto;
    if (photo == null) {
      emit(state.copyWith(saving: false));
      return saved;
    }
    emit(state.copyWith(uploadingPhoto: true));
    final uploaded = await _repository.uploadDoctorPhoto(
      branchId,
      saved.id,
      photo,
    );
    if (isClosed) return null;
    switch (uploaded) {
      case Ok(:final value):
        emit(
          state.copyWith(
            saving: false,
            uploadingPhoto: false,
            clearSelectedPhoto: true,
            photoUrl: value,
            photoPreviewPending: value == null,
          ),
        );
        return saved.copyWith(photoUrl: value);
      case Err(:final failure):
        emit(
          state.copyWith(
            saving: false,
            uploadingPhoto: false,
            photoFailure: failure,
          ),
        );
        return null;
    }
  }
}
