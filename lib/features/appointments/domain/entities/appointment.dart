import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// The four appointment statuses (R11, CM-APPT-02).
enum AppointmentStatus { confirmed, attended, notAttended, cancelled }

/// Booked in the patient app, or entered by the clinic for a caller (R68).
enum AppointmentSource { app, phone }

/// The patient's gender as the Patients list shows it (R58).
enum Gender { male, female }

/// One yes/no answer from the booking's health questions (R15).
final class MedicalAnswer extends Equatable {
  const MedicalAnswer({required this.question, required this.yes});

  final String question;
  final bool yes;

  @override
  List<Object?> get props => [question, yes];
}

/// A file the patient uploaded with the booking.
final class MedicalReport extends Equatable {
  const MedicalReport({required this.title, required this.kind});

  final String title;

  /// File type as shown, e.g. "PDF".
  final String kind;

  @override
  List<Object?> get props => [title, kind];
}

final class Appointment extends Equatable {
  const Appointment({
    required this.id,
    required this.branchId,
    required this.at,
    required this.status,
    required this.source,
    required this.patientName,
    required this.doctorName,
    required this.speciality,
    this.doctorId,
    this.patientId,
    this.number,
    this.birthDate,
    this.gender,
    this.holderName,
    this.holderRelation,
    this.phone,
    this.answers = const [],
    this.reports = const [],
    this.cancelReason,
    this.version,
  });

  final String id;
  final String branchId;

  /// Booking number; phone bookings have none (canvas PhoneDetails).
  final int? number;

  /// Start time, Kuwait wall clock (R2). Start only, no duration (R22).
  final DateTime at;
  final AppointmentStatus status;
  final AppointmentSource source;

  /// The person being seen; a family member when booked for one (R14).
  final String patientName;
  final String? patientId;
  final DateTime? birthDate;

  /// Of the person being seen; callers by phone have none (R58).
  final Gender? gender;

  /// The account holder, when the patient is a family member.
  final String? holderName;

  /// How the patient relates to the holder ("ابن").
  final String? holderRelation;

  /// Always the holder's number (R14).
  final String? phone;

  /// The doctor whose start this is (Schedule, R68).
  final String? doctorId;

  /// Both languages: the interface picks one.
  final LocalizedName doctorName;
  final LocalizedName speciality;
  final List<MedicalAnswer> answers;
  final List<MedicalReport> reports;
  final String? cancelReason;

  /// The server's opaque revision, sent back when attendance changes.
  final String? version;

  bool get isPhone => source == AppointmentSource.phone;
  bool get isDependant => holderName != null;

  /// Its time has come (R16: attendance opens at the start time).
  bool hasStarted(DateTime now) => !at.isAfter(now);

  /// Waits for "Attended" or "Not attended" (R16, R64).
  // ASSUMPTION(design): phone bookings get no attendance actions; the
  // canvas draws none (STATUS D-023).
  bool needsAttendance(DateTime now) =>
      status == AppointmentStatus.confirmed && !isPhone && hasStarted(now);

  Appointment copyWith({
    AppointmentStatus? status,
    String? cancelReason,
    String? version,
  }) => Appointment(
    id: id,
    branchId: branchId,
    number: number,
    at: at,
    status: status ?? this.status,
    source: source,
    patientName: patientName,
    patientId: patientId,
    birthDate: birthDate,
    gender: gender,
    holderName: holderName,
    holderRelation: holderRelation,
    phone: phone,
    doctorId: doctorId,
    doctorName: doctorName,
    speciality: speciality,
    answers: answers,
    reports: reports,
    cancelReason: cancelReason ?? this.cancelReason,
    version: version ?? this.version,
  );

  @override
  List<Object?> get props => [
    id,
    branchId,
    number,
    at,
    status,
    source,
    patientName,
    patientId,
    birthDate,
    gender,
    holderName,
    holderRelation,
    phone,
    doctorId,
    doctorName,
    speciality,
    answers,
    reports,
    cancelReason,
    version,
  ];
}

/// A branch's appointments for today and its closed slots (R64).
final class DaySchedule extends Equatable {
  const DaySchedule({required this.appointments, required this.closedSlots});

  /// Every appointment today, cancelled ones included, by start time.
  final List<Appointment> appointments;

  /// "Closed today" counter.
  final int closedSlots;

  @override
  List<Object?> get props => [appointments, closedSlots];
}
