import 'package:equatable/equatable.dart';

/// The notification types drawn in the canvas (NotificationsAppointments,
/// NotificationsOther). Others wait for their design (STATUS D-019).
enum NotificationKind {
  /// A new booking from the patient app ("Appointments" tab).
  booking,
  emergency,
  patientCancelled,

  /// An account holder deleted their account; the appointment was
  /// cancelled with it.
  accountDeleted,
  adminEmergencyOff,
  insuranceUpdated,
  adBooked;

  /// Shown under "Appointments"; the rest under "Other".
  bool get isAppointment => this == booking;

  /// Grouped under "From the admin".
  bool get isFromAdmin =>
      this == adminEmergencyOff || this == insuranceUpdated || this == adBooked;
}

/// The appointment a notification is about.
final class NotificationAppointment extends Equatable {
  const NotificationAppointment({
    required this.number,
    required this.at,
    this.patientName,
    this.holderName,
    this.holderRelation,
    this.phone,
    this.doctorName,
    this.speciality,
  });

  final int number;
  final DateTime at;
  final String? patientName;

  /// The account holder, when they booked for a family member.
  final String? holderName;
  final String? holderRelation;
  final String? phone;
  final String? doctorName;
  final String? speciality;

  @override
  List<Object?> get props => [
    number,
    at,
    patientName,
    holderName,
    holderRelation,
    phone,
    doctorName,
    speciality,
  ];
}

final class ClinicNotification extends Equatable {
  const ClinicNotification({
    required this.id,
    required this.branchId,
    required this.kind,
    required this.at,
    this.read = false,
    this.appointment,
    this.emergencyNumber,
    this.patientName,
    this.adFrom,
    this.adTo,
  });

  final String id;
  final String branchId;
  final NotificationKind kind;

  /// When it arrived (Kuwait time).
  final DateTime at;
  final bool read;
  final NotificationAppointment? appointment;

  /// [NotificationKind.emergency] only.
  final int? emergencyNumber;
  final String? patientName;

  /// [NotificationKind.adBooked] only: the booked days.
  final DateTime? adFrom;
  final DateTime? adTo;

  ClinicNotification markedRead() => ClinicNotification(
    id: id,
    branchId: branchId,
    kind: kind,
    at: at,
    read: true,
    appointment: appointment,
    emergencyNumber: emergencyNumber,
    patientName: patientName,
    adFrom: adFrom,
    adTo: adTo,
  );

  @override
  List<Object?> get props => [
    id,
    branchId,
    kind,
    at,
    read,
    appointment,
    emergencyNumber,
    patientName,
    adFrom,
    adTo,
  ];
}
