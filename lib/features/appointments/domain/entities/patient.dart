import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/text/digits.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';

/// One row of «المرضى» (R58): an actual patient or dependant who booked
/// through the app at this branch, however many times.
final class Patient extends Equatable {
  const Patient({
    required this.id,
    required this.name,
    required this.phone,
    required this.bookings,
    required this.lastAt,
    this.gender,
    this.birthDate,
    this.holderName,
    this.holderRelation,
  });

  final String id;
  final String name;
  final Gender? gender;
  final DateTime? birthDate;

  /// The account holder's number: a dependant has none of their own (R14).
  final String phone;
  final String? holderName;
  final String? holderRelation;

  /// How many appointments the patient has at this branch.
  final int bookings;

  /// Start of the latest appointment.
  final DateTime lastAt;

  bool get isDependant => holderName != null;

  /// Search by name or phone (R58).
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final digits = _phoneDigits(q);
    return name.toLowerCase().contains(q) ||
        (digits.isNotEmpty && _phoneDigits(phone).contains(digits));
  }

  static String _phoneDigits(String value) =>
      latinDigits(value).replaceAll(RegExp(r'\D'), '');

  @override
  List<Object?> get props => [
    id,
    name,
    gender,
    birthDate,
    phone,
    holderName,
    holderRelation,
    bookings,
    lastAt,
  ];
}
