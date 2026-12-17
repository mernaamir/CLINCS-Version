import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';

/// The schedule API. Throws `ApiException`; the repository maps it.
abstract interface class ScheduleRemoteDataSource {
  Future<List<Doctor>> doctors(String branchId);

  Future<List<DoctorDay>> days(
    String branchId,
    String doctorId,
    DateTime from,
    int count,
  );

  Future<Appointment> bookPhone(PhoneBookingRequest request);

  Future<void> closeSlot(String branchId, String doctorId, DateTime at);

  Future<void> openClosedSlot(
    String branchId,
    String doctorId,
    DateTime at, {
    String? blockId,
  });
}
