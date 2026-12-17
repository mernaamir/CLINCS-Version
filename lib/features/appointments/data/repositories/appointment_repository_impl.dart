import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/appointment_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/appointment_repository.dart';

final class AppointmentRepositoryImpl implements AppointmentRepository {
  const AppointmentRepositoryImpl(this._remote);

  final AppointmentRemoteDataSource _remote;

  @override
  Future<Result<DaySchedule>> today(String branchId, {bool refresh = false}) =>
      guard(() => _remote.today(branchId, refresh: refresh));

  @override
  Future<Result<Appointment>> setAttendance(
    String appointmentId,
    AppointmentStatus status,
  ) => guard(() => _remote.setAttendance(appointmentId, status));

  @override
  Future<Result<Appointment>> cancel(String appointmentId, String reason) =>
      guard(() => _remote.cancel(appointmentId, reason.trim()));

  @override
  Future<Result<void>> openPhoneSlot(String appointmentId) =>
      guard(() => _remote.openPhoneSlot(appointmentId));
}
