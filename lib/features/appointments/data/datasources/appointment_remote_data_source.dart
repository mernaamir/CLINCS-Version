import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';

/// The appointments API. Throws `ApiException`; the repository maps it.
abstract interface class AppointmentRemoteDataSource {
  /// [refresh] asks the server again instead of the last answer.
  Future<DaySchedule> today(String branchId, {bool refresh = false});

  Future<Appointment> setAttendance(String id, AppointmentStatus status);

  Future<Appointment> cancel(String id, String reason);

  Future<void> openPhoneSlot(String id);
}
