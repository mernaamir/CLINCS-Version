import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// Specialities, services, doctors, their weekly starts and leave
/// (R21–R26, R40). Additions and edits are drafts until «حدّث وانشر»;
/// removals are immediate (canvas Doctors, R39).
abstract interface class CatalogueRepository {
  Future<Result<Catalogue>> catalogue(String branchId);

  Future<Result<Speciality>> addSpeciality(String branchId, LocalizedName name);

  /// A `ConflictFailure` while the speciality still has doctors (R25).
  Future<Result<void>> deleteSpeciality(String branchId, String specialityId);

  Future<Result<Service>> addService(
    String branchId,
    String specialityId,
    LocalizedName name,
  );

  Future<Result<void>> deleteService(
    String branchId,
    String specialityId,
    String serviceId,
  );

  /// Creates the doctor when [doctor] has no id, then saves the week.
  /// [onProfileSaved] lets the form retry with the saved id if the week fails.
  Future<Result<DoctorProfile>> saveDoctor(
    String branchId,
    DoctorProfile doctor, {
    void Function(String doctorId)? onProfileSaved,
  });

  /// A null URL means the upload succeeded and the preview is still pending.
  Future<Result<String?>> uploadDoctorPhoto(
    String branchId,
    String doctorId,
    ImageUpload image,
  );

  /// Adds an existing doctor to one more speciality (R23).
  Future<Result<void>> link(
    String branchId,
    String doctorId,
    Membership membership,
  );

  /// A `ConflictFailure` when it is the doctor's last speciality (R23).
  Future<Result<void>> unlink(
    String branchId,
    String doctorId,
    String specialityId,
  );

  /// The doctor's bookings from now on, cancelled ones left out (R40).
  Future<Result<List<Appointment>>> upcoming(String branchId, String doctorId);

  /// A `ConflictFailure` while upcoming bookings remain (R40).
  Future<Result<void>> deleteDoctor(String branchId, String doctorId);

  Future<Result<void>> saveWeek(String branchId, String doctorId, Week week);

  /// Leave that has not ended yet, soonest first.
  Future<Result<List<Leave>>> leaves(String branchId, String doctorId);

  /// Saved even when bookings fall on its dates (R21).
  Future<Result<Leave>> addLeave(
    String branchId,
    String doctorId,
    DateTime from,
    DateTime to,
  );

  Future<Result<void>> deleteLeave(String branchId, String leaveId);
}
