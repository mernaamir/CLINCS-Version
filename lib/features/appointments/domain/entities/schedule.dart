import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// A doctor of the branch as Schedule lists them: once, with every
/// speciality (canvas DoctorPicker, CM-SCHED-07).
final class Doctor extends Equatable {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialities,
  });

  final String id;
  final LocalizedName name;
  final List<Speciality> specialities;

  /// Search in either language (R67).
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.ar.contains(q) || name.en.toLowerCase().contains(q);
  }

  @override
  List<Object?> get props => [id, name, specialities];
}

/// What a start time shows (R68): a colour and a word each.
enum SlotKind {
  /// Open: tapping it books a caller.
  free,

  /// Its time has gone and nobody booked it: not tappable.
  past,

  /// Booked in the patient app.
  app,

  /// Booked by the clinic for a caller.
  phone,

  /// Closed by the clinic without a booking; patients see it booked.
  closed,

  /// The server returned a booking without identifying its source.
  booked,

  /// A scheduled start for which booking availability is unknown.
  unverified,
}

/// One start time of a doctor (R22: starts only, no duration).
final class Slot extends Equatable {
  const Slot({
    required this.at,
    required this.kind,
    this.appointment,
    this.remainingCapacity,
    this.blockId,
  });

  final DateTime at;
  final SlotKind kind;

  /// The booking, for [SlotKind.app], [SlotKind.phone] and [SlotKind.booked].
  final Appointment? appointment;

  /// Unused places at a confirmed available start.
  final int? remainingCapacity;

  /// The ID of a legacy closed start in the server snapshot.
  final String? blockId;

  @override
  List<Object?> get props => [
    at,
    kind,
    appointment,
    remainingCapacity,
    blockId,
  ];
}

/// Whether the doctor works on a day.
enum DayKind {
  working,

  /// Not one of the doctor's weekdays.
  off,

  /// A saved leave covers it (R21: leave wins over the weekdays).
  leave,
}

/// A doctor's starts on one date.
final class DoctorDay extends Equatable {
  const DoctorDay({
    required this.date,
    required this.kind,
    this.slots = const [],
    this.availabilityKnown = true,
  });

  final DateTime date;
  final DayKind kind;
  final List<Slot> slots;
  final bool availabilityKnown;

  /// «٢ متاح» under the day and in the day's summary.
  int get freeCount => slots.where((s) => s.kind == SlotKind.free).length;

  @override
  List<Object?> get props => [date, kind, slots, availabilityKnown];
}

/// A caller's booking as the form sends it (R20, R69).
final class PhoneBookingRequest extends Equatable {
  const PhoneBookingRequest({
    required this.branchId,
    required this.doctorId,
    required this.at,
    required this.speciality,
    required this.patientName,
    required this.birthDate,
    required this.phone,
    required this.civilId,
    this.idempotencyKey,
  });

  final String branchId;
  final String doctorId;
  final DateTime at;
  final Speciality? speciality;
  final String patientName;
  final DateTime birthDate;

  /// Eight digits, Kuwait (R20).
  final String phone;
  final String civilId;
  final String? idempotencyKey;

  @override
  List<Object?> get props => [
    branchId,
    doctorId,
    at,
    speciality,
    patientName,
    birthDate,
    phone,
    civilId,
    idempotencyKey,
  ];
}
