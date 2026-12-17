import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/clinic_workspace.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/slot_availability.dart';

/// Projects the clinic's shared snapshot into the one-day timetable.
abstract final class TimetableModel {
  static Timetable fromWorkspace(
    ClinicWorkspace workspace,
    String branchId,
    DateTime date,
    DateTime now,
  ) {
    final day = dateOnly(date);
    final appointments = workspace.appointmentsOf(branchId, day, day);
    final availability = SlotAvailability(workspace, branchId, appointments);
    final catalogue = workspace.catalogueOf(branchId);
    final doctors = {
      for (final doctor in workspace.scheduleDoctorsOf(branchId))
        doctor.id: doctor,
    };
    final bookings = <String, Map<DateTime, List<Appointment>>>{};
    for (final appointment in appointments) {
      final doctorId = appointment.doctorId;
      if (doctorId == null) continue;
      final byTime = bookings[doctorId] ??= {};
      (byTime[appointment.at] ??= []).add(appointment);
      // An appointment remains in the timetable after its doctor is deleted.
      doctors.putIfAbsent(
        doctorId,
        () => Doctor(
          id: doctorId,
          name: appointment.doctorName,
          specialities: const [],
        ),
      );
    }

    final closed = <ClosedTime>[];
    final rows = <DateTime, Map<String, TimetableCell>>{};
    for (final doctor in doctors.values) {
      final profile = catalogue.doctor(doctor.id);
      final hours = profile == null
          ? const WeekDay()
          : workspace.doctorPlanOn(branchId, profile, day).hours;
      final starts = {
        if (hours.working)
          for (final minute in hours.starts)
            DateTime(day.year, day.month, day.day, 0, minute): minute,
      };
      final visits = bookings[doctor.id] ?? const {};
      final blocked = <DateTime, int>{};
      for (final block in availability.blocksOn(doctor.id, day)) {
        final at = block.at!;
        blocked.update(at, (count) => count + 1, ifAbsent: () => 1);
        if (block.id != null) {
          closed.add(ClosedTime(doctor: doctor, at: at, id: block.id));
        }
      }
      final availabilityKnown = availability.knownOn(doctor.id, day);
      for (final at in {...starts.keys, ...visits.keys, ...blocked.keys}) {
        final minute = starts[at];
        final cell = _cell(
          at: at,
          now: now,
          bookings: visits[at] ?? const [],
          blocked: blocked[at] ?? 0,
          capacity: minute == null ? null : hours.capacityAt(minute),
          availabilityKnown: availabilityKnown,
        );
        (rows[at] ??= {})[doctor.id] = cell;
      }
    }

    final times = rows.keys.toList()..sort();
    return Timetable(
      date: day,
      doctors: List.unmodifiable(doctors.values),
      rows: List.unmodifiable([
        for (final time in times)
          TimetableRow(at: time, cells: Map.unmodifiable(rows[time]!)),
      ]),
      closed: List.unmodifiable(closed..sort((a, b) => a.at.compareTo(b.at))),
    );
  }

  static TimetableCell _cell({
    required DateTime at,
    required DateTime now,
    required List<Appointment> bookings,
    required int blocked,
    required int? capacity,
    required bool availabilityKnown,
  }) {
    final active = <Slot>[];
    final cancelled = <Appointment>[];
    for (final booking in bookings) {
      if (booking.status == AppointmentStatus.cancelled) {
        cancelled.add(booking);
      } else {
        active.add(
          Slot(
            at: at,
            kind: booking.isPhone ? SlotKind.phone : SlotKind.app,
            appointment: booking,
          ),
        );
      }
    }

    final availability = capacity == null
        ? null
        : SlotAvailability.start(
            at: at,
            now: now,
            capacity: capacity,
            bookings: active.length,
            blocks: blocked,
            known: availabilityKnown,
          );
    return TimetableCell(
      slots: List.unmodifiable([
        ...active,
        if (blocked > 0) Slot(at: at, kind: SlotKind.closed),
        ?availability,
      ]),
      cancelled: List.unmodifiable(cancelled),
    );
  }
}
