import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/patient.dart';

final class PatientsState extends Equatable {
  const PatientsState({
    this.status = LoadStatus.loading,
    this.branchId,
    this.patients = const [],
    this.query = '',
    this.failure,
  });

  final LoadStatus status;
  final String? branchId;

  /// Everyone who booked through the app at this branch, by name (R58).
  final List<Patient> patients;

  /// What the search box holds.
  final String query;
  final Failure? failure;

  /// The patients the search leaves in the list.
  List<Patient> get shown => query.trim().isEmpty
      ? patients
      : [
          for (final p in patients)
            if (p.matches(query)) p,
        ];

  bool get hasNoPatients => patients.isEmpty;

  /// A search that matches nobody.
  bool get hasNoMatch => patients.isNotEmpty && shown.isEmpty;

  PatientsState copyWith({
    LoadStatus? status,
    List<Patient>? patients,
    String? query,
    Failure? failure,
  }) => PatientsState(
    status: status ?? this.status,
    branchId: branchId,
    patients: patients ?? this.patients,
    query: query ?? this.query,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [status, branchId, patients, query, failure];
}
