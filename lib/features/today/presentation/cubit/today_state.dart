import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/entities/emergency_request.dart';

final class TodayState extends Equatable {
  const TodayState({
    this.status = LoadStatus.loading,
    this.branchId,
    this.appointments = const [],
    this.emergencies = const [],
    this.closedSlots = 0,
    this.marked = const {},
    this.savingAttendance = const {},
    this.clockRevision = 0,
    this.busy = false,
    this.failure,
  });

  final LoadStatus status;
  final String? branchId;

  /// Every appointment today, cancelled ones included, by start time.
  final List<Appointment> appointments;

  /// Today's emergency requests, newest first.
  final List<EmergencyRequest> emergencies;
  final int closedSlots;

  /// Appointments marked on this screen, with the status before, so each
  /// keeps its «تراجع» (canvas Today, Attendance).
  final Map<String, AppointmentStatus> marked;
  final Set<String> savingAttendance;
  final int clockRevision;

  /// A cancel or "open the time" request is on its way.
  final bool busy;
  final Failure? failure;

  /// The list on Today: cancelled ones leave it (R64).
  List<Appointment> get listed => [
    for (final a in appointments)
      if (a.status != AppointmentStatus.cancelled) a,
  ];

  /// «موعد اليوم».
  int get bookedCount => listed.length;

  /// «ملغية اليوم».
  int get cancelledCount => appointments.length - listed.length;

  /// «تحتاج حضور» and the Today tab count (R63, R64).
  List<Appointment> needingAttendance(DateTime now) => [
    for (final a in listed)
      if (a.needsAttendance(now)) a,
  ];

  /// Appointments whose attendance can be marked: started, not by phone.
  List<Appointment> started(DateTime now) => [
    for (final a in listed)
      if (!a.isPhone && a.hasStarted(now)) a,
  ];

  /// «طوارئ جديدة» and the Emergency tab count.
  List<EmergencyRequest> get newEmergencies => [
    for (final r in emergencies)
      if (r.isNew) r,
  ];

  /// The next appointment that has not started (DayProgress line).
  Appointment? next(DateTime now) {
    for (final a in listed) {
      if (!a.hasStarted(now)) return a;
    }
    return null;
  }

  TodayState copyWith({
    LoadStatus? status,
    String? branchId,
    List<Appointment>? appointments,
    List<EmergencyRequest>? emergencies,
    int? closedSlots,
    Map<String, AppointmentStatus>? marked,
    Set<String>? savingAttendance,
    int? clockRevision,
    bool? busy,
    Failure? failure,
  }) => TodayState(
    status: status ?? this.status,
    branchId: branchId ?? this.branchId,
    appointments: appointments ?? this.appointments,
    emergencies: emergencies ?? this.emergencies,
    closedSlots: closedSlots ?? this.closedSlots,
    marked: marked ?? this.marked,
    savingAttendance: savingAttendance ?? this.savingAttendance,
    clockRevision: clockRevision ?? this.clockRevision,
    busy: busy ?? this.busy,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    branchId,
    appointments,
    emergencies,
    closedSlots,
    marked,
    savingAttendance,
    clockRevision,
    busy,
    failure,
  ];
}
