import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';

/// Account data shared by the API and local fixtures.
final class ClinicAccountModel {
  const ClinicAccountModel({
    required this.email,
    required this.clinicName,
    required this.status,
  });

  factory ClinicAccountModel.fromJson(Map<String, Object?> json) =>
      ClinicAccountModel(
        email: json['email']! as String,
        clinicName: json['clinic_name']! as String,
        status: json['status']! as String,
      );

  factory ClinicAccountModel.fromApi(Map<String, Object?> json) {
    if (json case {
      'email': final String email,
      'status': final String status,
      'name': {'ar': final String ar, 'en': final String en},
      'updatedAt': String(),
    }) {
      return ClinicAccountModel(
        email: email,
        clinicName: ar.isNotEmpty ? ar : en,
        status: status,
      );
    }
    throw const FormatException('Invalid clinic account response');
  }

  final String email;
  final String clinicName;
  final String status;

  ClinicAccount toEntity() => ClinicAccount(
    email: email,
    clinicName: clinicName,
    status: status == 'approved'
        ? AccountStatus.approved
        : AccountStatus.pending,
  );
}
