import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';

/// What opens «ملف الطبيب»: an existing [doctor], or a new one in
/// [specialityId] (R23: the speciality comes first).
final class DoctorFormArgs {
  const DoctorFormArgs.edit({
    required this.branchId,
    required this.catalogue,
    required DoctorProfile this.doctor,
  }) : specialityId = null;

  const DoctorFormArgs.create({
    required this.branchId,
    required this.catalogue,
    required String this.specialityId,
  }) : doctor = null;

  final String branchId;
  final Catalogue catalogue;
  final DoctorProfile? doctor;
  final String? specialityId;
}
