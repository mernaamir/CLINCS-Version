import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/schedule_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/schedule_repository.dart';

final class ScheduleRepositoryImpl implements ScheduleRepository {
  const ScheduleRepositoryImpl(this._remote);

  final ScheduleRemoteDataSource _remote;

  @override
  Future<Result<List<Doctor>>> doctors(String branchId) =>
      guard(() => _remote.doctors(branchId));

  @override
  Future<Result<List<DoctorDay>>> days(
    String branchId,
    String doctorId,
    DateTime from,
    int count,
  ) => guard(() => _remote.days(branchId, doctorId, from, count));

  @override
  Future<Result<Appointment>> bookPhone(PhoneBookingRequest request) =>
      guard(() => _remote.bookPhone(request));

  @override
  Future<Result<void>> closeSlot(
    String branchId,
    String doctorId,
    DateTime at,
  ) => guard(() => _remote.closeSlot(branchId, doctorId, at));

  @override
  Future<Result<void>> openClosedSlot(
    String branchId,
    String doctorId,
    DateTime at, {
    String? blockId,
  }) => guard(
    () => _remote.openClosedSlot(branchId, doctorId, at, blockId: blockId),
  );
}
