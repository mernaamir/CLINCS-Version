import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/week_guard.dart';

/// One certificate in the form (R26). [open] while its two fields show;
/// «إضافة» closes it once both names are there.
final class CertificateDraft extends Equatable {
  const CertificateDraft({
    required this.id,
    this.ar = '',
    this.en = '',
    this.open = false,
  });

  /// Stable while others are added or deleted (the fields keep their text).
  final int id;
  final String ar;
  final String en;
  final bool open;

  bool get isEmpty => ar.trim().isEmpty && en.trim().isEmpty;
  bool get isComplete => ar.trim().isNotEmpty && en.trim().isNotEmpty;

  /// One name only: blocks the whole form (CM-DOC-07).
  bool get isPartial => !isEmpty && !isComplete;

  CertificateDraft copyWith({String? ar, String? en, bool? open}) =>
      CertificateDraft(
        id: id,
        ar: ar ?? this.ar,
        en: en ?? this.en,
        open: open ?? this.open,
      );

  @override
  List<Object?> get props => [id, ar, en, open];
}

/// The text fields the clinic must fill (R53: whitespace is empty).
enum DoctorField { nameAr, nameEn, titleAr, titleEn, bioAr, bioEn }

/// What keeps the form from saving, first problem first.
sealed class FormBlock extends Equatable {
  const FormBlock();

  @override
  List<Object?> get props => [];
}

final class MissingFields extends FormBlock {
  const MissingFields();
}

/// Certificate [number] (from 1) lacks one of its names.
final class PartialCertificate extends FormBlock {
  const PartialCertificate({required this.number, required this.missingEn});

  final int number;
  final bool missingEn;

  @override
  List<Object?> get props => [number, missingEn];
}

final class DoctorFormState extends Equatable {
  const DoctorFormState({
    required this.id,
    required this.specialities,
    this.fields = const {},
    this.gender,
    this.instagram = '',
    this.certificates = const [],
    this.checked = const {},
    this.memberships = const [],
    this.week = emptyWeek,
    this.guard,
    this.showErrors = false,
    this.saving = false,
    this.failure,
    this.photoUrl,
    this.selectedPhoto,
    this.uploadingPhoto = false,
    this.photoPreviewPending = false,
    this.photoFailure,
  });

  /// Empty for a new doctor.
  final String id;

  /// The branch's specialities, for the services under each membership.
  final List<Speciality> specialities;
  final Map<DoctorField, String> fields;
  final Gender? gender;
  final String instagram;
  final List<CertificateDraft> certificates;

  /// Certificates whose «إضافة» was pressed: their errors show.
  final Set<int> checked;
  final List<Membership> memberships;
  final Week week;

  /// Booked starts of an existing doctor; none for a new one.
  final WeekGuard? guard;

  /// After the first «حفظ»: every problem shows.
  final bool showErrors;
  final bool saving;
  final Failure? failure;
  final String? photoUrl;
  final ImageUpload? selectedPhoto;
  final bool uploadingPhoto;
  final bool photoPreviewPending;
  final Failure? photoFailure;

  bool get isNew => id.isEmpty;

  String field(DoctorField f) => fields[f] ?? '';

  bool isMissing(DoctorField f) => field(f).trim().isEmpty;

  bool get genderMissing => gender == null;

  /// The error under a certificate's fields, when it shows.
  bool showCertificateError(int index) =>
      certificates[index].isPartial && (showErrors || checked.contains(index));

  FormBlock? get block {
    if (DoctorField.values.any(isMissing) || genderMissing) {
      return const MissingFields();
    }
    for (var i = 0; i < certificates.length; i++) {
      final c = certificates[i];
      if (c.isPartial) {
        return PartialCertificate(
          number: i + 1,
          missingEn: c.en.trim().isEmpty,
        );
      }
    }
    return null;
  }

  DoctorFormState copyWith({
    Map<DoctorField, String>? fields,
    Gender? gender,
    String? instagram,
    List<CertificateDraft>? certificates,
    Set<int>? checked,
    List<Membership>? memberships,
    Week? week,
    WeekGuard? guard,
    bool? showErrors,
    bool? saving,
    Failure? failure,
    String? photoUrl,
    ImageUpload? selectedPhoto,
    bool clearSelectedPhoto = false,
    bool? uploadingPhoto,
    bool? photoPreviewPending,
    Failure? photoFailure,
  }) => DoctorFormState(
    id: id,
    specialities: specialities,
    fields: fields ?? this.fields,
    gender: gender ?? this.gender,
    instagram: instagram ?? this.instagram,
    certificates: certificates ?? this.certificates,
    checked: checked ?? this.checked,
    memberships: memberships ?? this.memberships,
    week: week ?? this.week,
    guard: guard ?? this.guard,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    failure: failure,
    photoUrl: photoUrl ?? this.photoUrl,
    selectedPhoto: clearSelectedPhoto
        ? null
        : selectedPhoto ?? this.selectedPhoto,
    uploadingPhoto: uploadingPhoto ?? this.uploadingPhoto,
    photoPreviewPending: photoPreviewPending ?? this.photoPreviewPending,
    photoFailure: photoFailure,
  );

  @override
  List<Object?> get props => [
    id,
    specialities,
    fields,
    gender,
    instagram,
    certificates,
    checked,
    memberships,
    week,
    guard,
    showErrors,
    saving,
    failure,
    photoUrl,
    selectedPhoto,
    uploadingPhoto,
    photoPreviewPending,
    photoFailure,
  ];
}
