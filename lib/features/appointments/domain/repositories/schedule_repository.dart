import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';

/// The branch's doctors and their starts, and what the clinic does to a
/// start from Schedule (R66–R70). Cancelling a booking and opening a phone
/// booking go through `AppointmentRepository`.
abstract interface class ScheduleRepository {
  Future<Result<List<Doctor>>> doctors(String branchId);

  /// [count] days of [doctorId] from [from] (Kuwait dates, R2).
  Future<Result<List<DoctorDay>>> days(
    String branchId,
    String doctorId,
    DateTime from,
    int count,
  );

  /// Saved at once. A `ConflictFailure` means the start was booked first
  /// elsewhere (R69).
  Future<Result<Appointment>> bookPhone(PhoneBookingRequest request);

  /// «تسكير الوقت بدون حجز».
  Future<Result<void>> closeSlot(String branchId, String doctorId, DateTime at);

  /// «فتح الوقت» on a closed start: open to patients at once (R70).
  Future<Result<void>> openClosedSlot(
    String branchId,
    String doctorId,
    DateTime at, {
    String? blockId,
  });
}
