import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/catalogue_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

final class CatalogueRepositoryImpl implements CatalogueRepository {
  const CatalogueRepositoryImpl(this._remote);

  final CatalogueRemoteDataSource _remote;

  @override
  Future<Result<Catalogue>> catalogue(String branchId) =>
      guard(() => _remote.catalogue(branchId));

  @override
  Future<Result<Speciality>> addSpeciality(
    String branchId,
    LocalizedName name,
  ) => guard(() => _remote.addSpeciality(branchId, name));

  @override
  Future<Result<void>> deleteSpeciality(String branchId, String specialityId) =>
      guard(() => _remote.deleteSpeciality(branchId, specialityId));

  @override
  Future<Result<Service>> addService(
    String branchId,
    String specialityId,
    LocalizedName name,
  ) => guard(() => _remote.addService(branchId, specialityId, name));

  @override
  Future<Result<void>> deleteService(
    String branchId,
    String specialityId,
    String serviceId,
  ) => guard(() => _remote.deleteService(branchId, specialityId, serviceId));

  @override
  Future<Result<DoctorProfile>> saveDoctor(
    String branchId,
    DoctorProfile doctor, {
    void Function(String doctorId)? onProfileSaved,
  }) => guard(() async {
    // Q-36: each request commits separately. Retain the returned id on retry.
    final saved = await _remote.saveDoctorProfile(branchId, doctor);
    onProfileSaved?.call(saved.id);
    await _remote.saveWeek(branchId, saved.id, doctor.week);
    return saved.copyWith(week: doctor.week);
  });

  @override
  Future<Result<String?>> uploadDoctorPhoto(
    String branchId,
    String doctorId,
    ImageUpload image,
  ) => guard(() => _remote.uploadDoctorPhoto(branchId, doctorId, image));

  @override
  Future<Result<void>> link(
    String branchId,
    String doctorId,
    Membership membership,
  ) => guard(() => _remote.link(branchId, doctorId, membership));

  @override
  Future<Result<void>> unlink(
    String branchId,
    String doctorId,
    String specialityId,
  ) => guard(() => _remote.unlink(branchId, doctorId, specialityId));

  @override
  Future<Result<List<Appointment>>> upcoming(
    String branchId,
    String doctorId,
  ) => guard(() => _remote.upcoming(branchId, doctorId));

  @override
  Future<Result<void>> deleteDoctor(String branchId, String doctorId) =>
      guard(() => _remote.deleteDoctor(branchId, doctorId));

  @override
  Future<Result<void>> saveWeek(String branchId, String doctorId, Week week) =>
      guard(() => _remote.saveWeek(branchId, doctorId, week));

  @override
  Future<Result<List<Leave>>> leaves(String branchId, String doctorId) =>
      guard(() => _remote.leaves(branchId, doctorId));

  @override
  Future<Result<Leave>> addLeave(
    String branchId,
    String doctorId,
    DateTime from,
    DateTime to,
  ) => guard(() => _remote.addLeave(branchId, doctorId, from, to));

  @override
  Future<Result<void>> deleteLeave(String branchId, String leaveId) =>
      guard(() => _remote.deleteLeave(branchId, leaveId));
}
