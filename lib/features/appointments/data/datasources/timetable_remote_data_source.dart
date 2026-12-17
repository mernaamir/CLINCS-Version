import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';

/// The all-appointments API. Throws `ApiException`; the repository maps it.
abstract interface class TimetableRemoteDataSource {
  Future<Timetable> day(String branchId, DateTime date, {bool refresh = false});

  Future<List<Appointment>> range(
    String branchId,
    DateTime from,
    DateTime to, {
    bool refresh = false,
  });
}
