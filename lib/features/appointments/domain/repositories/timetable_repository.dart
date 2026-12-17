import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';

/// «كل المواعيد»: the branch's whole timetable, one day or a range (R12).
abstract interface class TimetableRepository {
  /// Every doctor's times on [date], cancelled bookings under a freed cell.
  Future<Result<Timetable>> day(
    String branchId,
    DateTime date, {
    bool refresh = false,
  });

  /// Every appointment from [from] to [to] inclusive, by start time,
  /// cancelled ones included.
  Future<Result<List<Appointment>>> range(
    String branchId,
    DateTime from,
    DateTime to, {
    bool refresh = false,
  });
}
