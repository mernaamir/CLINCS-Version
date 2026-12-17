import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';

/// What one doctor has at one time of the day (canvas AllAppointments).
final class TimetableCell extends Equatable {
  const TimetableCell({this.slots = const [], this.cancelled = const []});

  /// Each booking and any remaining availability at this start.
  final List<Slot> slots;

  /// Bookings cancelled at this start, drawn struck out under a freed
  /// cell (R12).
  final List<Appointment> cancelled;

  bool get isEmpty => slots.isEmpty && cancelled.isEmpty;

  int get bookings => slots.where((slot) => slot.appointment != null).length;

  @override
  List<Object?> get props => [slots, cancelled];
}

/// One entered time and each doctor's cell at it.
final class TimetableRow extends Equatable {
  const TimetableRow({required this.at, required this.cells});

  final DateTime at;

  /// By doctor id.
  final Map<String, TimetableCell> cells;

  /// Appointments held at this time; cancelled ones are not counted (R12).
  int get bookings =>
      cells.values.fold(0, (total, cell) => total + cell.bookings);

  @override
  List<Object?> get props => [at, cells];
}

/// A start closed without a booking.
final class ClosedTime extends Equatable {
  const ClosedTime({required this.doctor, required this.at, this.id});

  final Doctor doctor;
  final DateTime at;
  final String? id;

  @override
  List<Object?> get props => [doctor, at, id];
}

/// One day for every doctor of the branch: rows are the distinct times,
/// columns the doctors (R12, CM-APPT-08a).
final class Timetable extends Equatable {
  const Timetable({
    required this.date,
    required this.doctors,
    required this.rows,
    required this.closed,
  });

  final DateTime date;
  final List<Doctor> doctors;
  final List<TimetableRow> rows;
  final List<ClosedTime> closed;

  @override
  List<Object?> get props => [date, doctors, rows, closed];
}
