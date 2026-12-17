import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/patient_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/timetable_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/patient.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/models/timetable_model.dart';

final class BootstrapAppointmentDataSource
    implements PatientRemoteDataSource, TimetableRemoteDataSource {
  const BootstrapAppointmentDataSource(this._workspace, this._clock);

  final WorkspaceRemoteDataSource _workspace;
  final Clock _clock;

  @override
  Future<List<Appointment>> range(
    String branchId,
    DateTime from,
    DateTime to, {
    bool refresh = false,
  }) async => (await _workspace.load(
    refresh: refresh,
  )).appointmentsOf(branchId, from, to);

  @override
  Future<List<Patient>> patients(
    String branchId, {
    bool refresh = false,
  }) async {
    final workspace = await _workspace.load(refresh: refresh);
    final byPatient = <String, List<Appointment>>{};
    for (final appointment in workspace.appointments) {
      final id = appointment.patientId;
      if (appointment.branchId != branchId || id == null) continue;
      (byPatient[id] ??= []).add(appointment);
    }

    final patients = <Patient>[];
    for (final MapEntry(key: id, value: visits) in byPatient.entries) {
      visits.sort((a, b) => b.at.compareTo(a.at));
      final details = visits.where((a) => a.patientName.isNotEmpty).firstOrNull;
      if (details == null) continue;
      patients.add(
        Patient(
          id: id,
          name: details.patientName,
          gender: details.gender,
          birthDate: details.birthDate,
          phone: details.phone ?? '',
          holderName: details.holderName,
          holderRelation: details.holderRelation,
          bookings: visits.length,
          lastAt: visits.first.at,
        ),
      );
    }
    return List.unmodifiable(
      patients..sort((a, b) => a.name.compareTo(b.name)),
    );
  }

  @override
  Future<Timetable> day(
    String branchId,
    DateTime date, {
    bool refresh = false,
  }) async => TimetableModel.fromWorkspace(
    await _workspace.load(refresh: refresh),
    branchId,
    date,
    _clock.now(),
  );
}
