import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';

abstract interface class AppointmentRepository {
  /// The branch's appointments for today (Kuwait date, R2). [refresh]
  /// asks the server again instead of the last answer.
  Future<Result<DaySchedule>> today(String branchId, {bool refresh = false});

  /// Attended, not attended, or back to confirmed (undo). Saved at once,
  /// no publish step (R16).
  Future<Result<Appointment>> setAttendance(
    String appointmentId,
    AppointmentStatus status,
  );

  /// The reason reaches the account holder (R17).
  Future<Result<Appointment>> cancel(String appointmentId, String reason);

  /// Frees a phone booking's time (canvas PhoneDetails «فتح الوقت»).
  Future<Result<void>> openPhoneSlot(String appointmentId);
}
