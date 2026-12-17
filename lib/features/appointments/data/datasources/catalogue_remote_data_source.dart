import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// The catalogue API. Throws `ApiException`; the repository maps it.
abstract interface class CatalogueRemoteDataSource {
  Future<Catalogue> catalogue(String branchId);

  Future<Speciality> addSpeciality(String branchId, LocalizedName name);

  Future<void> deleteSpeciality(String branchId, String specialityId);

  Future<Service> addService(
    String branchId,
    String specialityId,
    LocalizedName name,
  );

  Future<void> deleteService(
    String branchId,
    String specialityId,
    String serviceId,
  );

  Future<DoctorProfile> saveDoctorProfile(
    String branchId,
    DoctorProfile doctor,
  );

  Future<String?> uploadDoctorPhoto(
    String branchId,
    String doctorId,
    ImageUpload image,
  );

  Future<void> link(String branchId, String doctorId, Membership membership);

  Future<void> unlink(String branchId, String doctorId, String specialityId);

  Future<List<Appointment>> upcoming(String branchId, String doctorId);

  Future<void> deleteDoctor(String branchId, String doctorId);

  Future<void> saveWeek(String branchId, String doctorId, Week week);

  Future<List<Leave>> leaves(String branchId, String doctorId);

  Future<Leave> addLeave(
    String branchId,
    String doctorId,
    DateTime from,
    DateTime to,
  );

  Future<void> deleteLeave(String branchId, String leaveId);
}
