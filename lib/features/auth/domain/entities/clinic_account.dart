import 'package:equatable/equatable.dart';

/// Where a clinic's registration stands (R60). There is no rejection
/// (CM-ACC-05): a request stays pending until the admin approves it.
enum AccountStatus { approved, pending }

/// The one shared clinic account all staff sign in with (R28, CM-ACC-06).
final class ClinicAccount extends Equatable {
  const ClinicAccount({
    required this.email,
    required this.clinicName,
    required this.status,
  });

  final String email;
  final String clinicName;
  final AccountStatus status;

  bool get isApproved => status == AccountStatus.approved;

  @override
  List<Object?> get props => [email, clinicName, status];
}
