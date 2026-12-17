import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// «يوم واحد» or «من – إلى» (canvas AllAppointments).
enum AllPeriod { day, range }

/// One date of the range list with its appointments.
typedef AppointmentDay = ({DateTime date, List<Appointment> items});

final class AllAppointmentsState extends Equatable {
  const AllAppointmentsState({
    this.status = LoadStatus.loading,
    this.branchId,
    this.period = AllPeriod.day,
    this.date,
    this.from,
    this.to,
    this.speciality,
    this.doctorId,
    this.doctors = const [],
    this.timetable,
    this.items = const [],
    this.busy = false,
    this.revision = 0,
    this.failure,
  });

  final LoadStatus status;
  final String? branchId;
  final AllPeriod period;

  /// The day shown in «يوم واحد».
  final DateTime? date;

  /// The range shown in «من – إلى».
  final DateTime? from;
  final DateTime? to;

  /// The speciality filter, by its Arabic name; null is «كل التخصصات».
  final String? speciality;

  /// The doctor filter; null is «كل الأطباء».
  final String? doctorId;

  /// The branch's doctors, for the two filters.
  final List<Doctor> doctors;

  /// The day's table («يوم واحد»).
  final Timetable? timetable;

  /// Every appointment of the range («من – إلى»), cancelled included.
  final List<Appointment> items;

  /// A closed time is being opened.
  final bool busy;

  /// Goes up after a saved change, so Today and Schedule can reload.
  final int revision;
  final Failure? failure;

  /// «لازم يكون بعد «من»»: nothing loads until it is fixed.
  bool get rangeInvalid =>
      from != null && to != null && dateOnly(to!).isBefore(dateOnly(from!));

  bool _doctorShown(Doctor d) =>
      (doctorId == null || d.id == doctorId) &&
      (speciality == null ||
          d.specialities.any((s) => s.name.ar == speciality));

  List<Doctor> get filterDoctors {
    final visible = {for (final doctor in doctors) doctor.id: doctor};
    if (period == AllPeriod.day) {
      for (final doctor in timetable?.doctors ?? const <Doctor>[]) {
        visible[doctor.id] = doctor;
      }
    } else {
      for (final appointment in items) {
        if (appointment.doctorId case final id?) {
          visible.putIfAbsent(
            id,
            () => Doctor(
              id: id,
              name: appointment.doctorName,
              specialities: const [],
            ),
          );
        }
      }
    }
    return visible.values.toList();
  }

  /// The specialities the branch's doctors offer, each once.
  List<LocalizedName> get specialities {
    final seen = <String>{};
    return [
      for (final d in filterDoctors)
        for (final s in d.specialities)
          if (seen.add(s.name.ar)) s.name,
    ];
  }

  /// The doctors the doctor filter offers: those of the chosen speciality.
  List<Doctor> get doctorOptions => [
    for (final d in filterDoctors)
      if (speciality == null ||
          d.specialities.any((s) => s.name.ar == speciality))
        d,
  ];

  /// The table's columns after both filters.
  List<Doctor> get visibleDoctors => [
    for (final d in timetable?.doctors ?? const <Doctor>[])
      if (_doctorShown(d)) d,
  ];

  /// The table's rows: a time at least one shown doctor has.
  List<TimetableRow> get visibleRows {
    final ids = visibleDoctors.map((d) => d.id).toSet();
    return [
      for (final row in timetable?.rows ?? const <TimetableRow>[])
        if (row.cells.entries.any(
          (e) => ids.contains(e.key) && !e.value.isEmpty,
        ))
          row,
    ];
  }

  /// Appointments the shown doctors hold at [row]; cancelled ones are not
  /// counted (R12).
  int rowBookings(TimetableRow row) {
    final ids = visibleDoctors.map((d) => d.id).toSet();
    return row.cells.entries
        .where((e) => ids.contains(e.key))
        .fold(0, (total, e) => total + e.value.bookings);
  }

  /// «٨ حجوزات» of the day.
  int get dayBookings =>
      visibleRows.fold(0, (sum, row) => sum + rowBookings(row));

  /// The day's closed times of the shown doctors.
  List<ClosedTime> get closed {
    final ids = visibleDoctors.map((d) => d.id).toSet();
    return [
      for (final c in timetable?.closed ?? const <ClosedTime>[])
        if (ids.contains(c.doctor.id)) c,
    ];
  }

  /// The range's appointments after both filters.
  List<Appointment> get shownItems => [
    for (final a in items)
      if ((doctorId == null || a.doctorId == doctorId) &&
          (speciality == null || a.speciality.ar == speciality))
        a,
  ];

  /// Day by day, cancelled ones included but not counted (R12).
  List<AppointmentDay> get groups {
    final days = <DateTime, List<Appointment>>{};
    for (final a in shownItems) {
      days.putIfAbsent(dateOnly(a.at), () => []).add(a);
    }
    return [for (final e in days.entries) (date: e.key, items: e.value)];
  }

  static bool _counts(Appointment a) => a.status != AppointmentStatus.cancelled;

  /// «٦ حجوزات» of the range.
  int get rangeBookings => shownItems.where(_counts).length;

  /// «في ٣ أيام»: the days that hold a counted booking.
  int get rangeDays => groups.where((g) => g.items.any(_counts)).length;

  AllAppointmentsState copyWith({
    LoadStatus? status,
    AllPeriod? period,
    DateTime? date,
    DateTime? from,
    DateTime? to,
    String? speciality,
    bool clearSpeciality = false,
    String? doctorId,
    bool clearDoctor = false,
    List<Doctor>? doctors,
    Timetable? timetable,
    bool clearTimetable = false,
    List<Appointment>? items,
    bool? busy,
    int? revision,
    Failure? failure,
  }) => AllAppointmentsState(
    status: status ?? this.status,
    branchId: branchId,
    period: period ?? this.period,
    date: date ?? this.date,
    from: from ?? this.from,
    to: to ?? this.to,
    speciality: clearSpeciality ? null : speciality ?? this.speciality,
    doctorId: clearDoctor ? null : doctorId ?? this.doctorId,
    doctors: doctors ?? this.doctors,
    timetable: clearTimetable ? null : timetable ?? this.timetable,
    items: items ?? this.items,
    busy: busy ?? this.busy,
    revision: revision ?? this.revision,
    failure: status == null ? failure ?? this.failure : failure,
  );

  @override
  List<Object?> get props => [
    status,
    branchId,
    period,
    date,
    from,
    to,
    speciality,
    doctorId,
    doctors,
    timetable,
    items,
    busy,
    revision,
    failure,
  ];
}
