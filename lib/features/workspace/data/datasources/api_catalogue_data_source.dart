import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/logging/app_logger.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/network/image_multipart.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/catalogue_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/models/doctor_model.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/clinic_workspace.dart';

/// Reads the clinic's working catalogue from bootstrap and shares successful
/// edits with every view through the same snapshot.
final class ApiCatalogueDataSource implements CatalogueRemoteDataSource {
  const ApiCatalogueDataSource(this._workspace, this._writer, this._clock);

  final WorkspaceRemoteDataSource _workspace;
  final BranchWriter _writer;
  final Clock _clock;

  @override
  Future<Catalogue> catalogue(String branchId) async =>
      (await _workspace.load()).catalogueOf(branchId);

  @override
  Future<Speciality> addSpeciality(String branchId, LocalizedName name) async {
    final response = await _writer.send(
      branchId,
      '/branches/$branchId/departments',
      method: 'POST',
      data: {'name': DoctorModel.bilingual(name)},
    );
    final speciality = Speciality(id: _id(response), name: name);
    _workspace.updateCatalogue(
      branchId,
      (current) =>
          current.copyWith(specialities: [...current.specialities, speciality]),
      draft: true,
    );
    return speciality;
  }

  @override
  Future<void> deleteSpeciality(String branchId, String specialityId) async {
    await _writer.send(
      branchId,
      '/branches/$branchId/departments/$specialityId',
      method: 'DELETE',
    );
    _workspace.updateCatalogue(
      branchId,
      (current) => current.copyWith(
        specialities: [
          for (final speciality in current.specialities)
            if (speciality.id != specialityId) speciality,
        ],
      ),
      draft: false,
    );
  }

  @override
  Future<Service> addService(
    String branchId,
    String specialityId,
    LocalizedName name,
  ) async {
    final response = await _writer.send(
      branchId,
      '/branches/$branchId/services',
      method: 'POST',
      data: {
        'name': DoctorModel.bilingual(name),
        'departmentId': int.parse(specialityId),
      },
    );
    final service = Service(id: _id(response), name: name);
    _workspace.updateCatalogue(
      branchId,
      (current) => current.copyWith(
        specialities: [
          for (final speciality in current.specialities)
            speciality.id == specialityId
                ? speciality.copyWith(
                    services: [...speciality.services, service],
                  )
                : speciality,
        ],
      ),
      draft: true,
    );
    return service;
  }

  @override
  Future<void> deleteService(
    String branchId,
    String specialityId,
    String serviceId,
  ) async {
    await _writer.send(
      branchId,
      '/branches/$branchId/services/$serviceId',
      method: 'DELETE',
    );
    _workspace.updateCatalogue(
      branchId,
      (current) => current.copyWith(
        specialities: [
          for (final speciality in current.specialities)
            speciality.id == specialityId
                ? speciality.copyWith(
                    services: [
                      for (final service in speciality.services)
                        if (service.id != serviceId) service,
                    ],
                  )
                : speciality,
        ],
        doctors: [
          for (final doctor in current.doctors)
            doctor.copyWith(
              memberships: [
                for (final membership in doctor.memberships)
                  membership.specialityId == specialityId
                      ? Membership(
                          specialityId: specialityId,
                          serviceIds: [
                            for (final id in membership.serviceIds)
                              if (id != serviceId) id,
                          ],
                        )
                      : membership,
              ],
            ),
        ],
      ),
      draft: false,
    );
  }

  @override
  Future<DoctorProfile> saveDoctorProfile(
    String branchId,
    DoctorProfile doctor,
  ) async {
    final creating = doctor.id.isEmpty;
    final path = '/branches/$branchId/doctors';
    final response = await _writer.send(
      branchId,
      creating ? path : '$path/${doctor.id}',
      method: creating ? 'POST' : 'PUT',
      data: {'doctor': DoctorModel.toApi(doctor)},
    );
    final id = creating ? _id(response) : doctor.id;
    // The profile can be saved even if the following weekly request fails.
    final saved = doctor.copyWith(id: id);
    _workspace.updateCatalogue(branchId, (current) {
      final existing = current.doctor(id);
      if (existing == null) {
        return current.copyWith(
          doctors: [
            ...current.doctors,
            saved.copyWith(week: emptyWeek),
          ],
        );
      }
      return current.copyWith(
        doctors: [
          for (final item in current.doctors)
            item.id == id ? saved.copyWith(week: item.week) : item,
        ],
      );
    }, draft: true);
    return saved;
  }

  @override
  Future<String?> uploadDoctorPhoto(
    String branchId,
    String doctorId,
    ImageUpload image,
  ) async {
    await _writer.send(
      branchId,
      '/branches/$branchId/doctors/$doctorId/photo',
      method: 'POST',
      image: imageMultipart(image),
    );
    _workspace.markDraft(branchId);
    try {
      final snapshot = await _workspace.load(refresh: true);
      final url = snapshot.catalogueOf(branchId).doctor(doctorId)?.photoUrl;
      return url == null || url.isEmpty ? null : url;
    } on Exception {
      AppLogger.warning('Could not refresh the doctor photo after upload.');
      return null;
    }
  }

  @override
  Future<void> link(
    String branchId,
    String doctorId,
    Membership membership,
  ) async {
    var doctor = await _doctor(branchId, doctorId);
    final specialityId = membership.specialityId;
    if (!doctor.isIn(specialityId)) {
      await _writer.send(
        branchId,
        '/branches/$branchId/doctors/$doctorId/departments/$specialityId',
        method: 'POST',
      );
      _updateDoctor(
        branchId,
        doctorId,
        (current) => current.copyWith(
          memberships: [
            ...current.memberships,
            Membership(specialityId: specialityId),
          ],
        ),
        draft: true,
      );
      doctor = await _doctor(branchId, doctorId);
    }
    if (membership.serviceIds.isEmpty) return;

    await saveDoctorProfile(
      branchId,
      doctor.copyWith(
        memberships: [
          for (final current in doctor.memberships)
            current.specialityId == specialityId ? membership : current,
        ],
      ),
    );
  }

  @override
  Future<void> unlink(
    String branchId,
    String doctorId,
    String specialityId,
  ) async {
    await _writer.send(
      branchId,
      '/branches/$branchId/doctors/$doctorId/departments/$specialityId',
      method: 'DELETE',
    );
    _updateDoctor(
      branchId,
      doctorId,
      (current) => current.copyWith(
        memberships: [
          for (final membership in current.memberships)
            if (membership.specialityId != specialityId) membership,
        ],
      ),
      draft: false,
    );
  }

  @override
  Future<List<Appointment>> upcoming(String branchId, String doctorId) async =>
      _upcoming(await _workspace.load(), branchId, doctorId);

  @override
  Future<void> deleteDoctor(String branchId, String doctorId) async {
    // ASSUMPTION(api): Q-10 and Q-26, the snapshot contains all upcoming
    // bookings and the server also rejects a removal if a booking remains.
    final latest = await _workspace.load(refresh: true);
    if (_upcoming(latest, branchId, doctorId).isNotEmpty) {
      throw const ApiException(statusCode: 409, code: 'doctor_has_bookings');
    }
    await _writer.send(
      branchId,
      '/branches/$branchId/doctors/$doctorId',
      method: 'DELETE',
    );
    // ASSUMPTION(api): Q-37, catalogue removals do not add a publish draft.
    _workspace.updateCatalogue(
      branchId,
      (current) => current.copyWith(
        doctors: [
          for (final doctor in current.doctors)
            if (doctor.id != doctorId) doctor,
        ],
      ),
      draft: false,
    );
  }

  @override
  Future<void> saveWeek(String branchId, String doctorId, Week week) async {
    await _writer.send(
      branchId,
      '/branches/$branchId/doctors/$doctorId/weekly',
      method: 'PUT',
      data: {'weekly': DoctorModel.weeklyToApi(week)},
    );
    _updateDoctor(
      branchId,
      doctorId,
      (current) => current.copyWith(week: week),
      draft: true,
    );
  }

  @override
  Future<List<Leave>> leaves(String branchId, String doctorId) async {
    final today = dateOnly(_clock.now());
    return ((await _workspace.load()).leaves[(branchId, doctorId)] ??
            const <Leave>[])
        .where((leave) => !leave.to.isBefore(today))
        .toList()
      ..sort((a, b) => a.from.compareTo(b.from));
  }

  @override
  Future<Leave> addLeave(
    String branchId,
    String doctorId,
    DateTime from,
    DateTime to,
  ) async {
    Leave? matching(ClinicWorkspace snapshot) =>
        (snapshot.leaves[(branchId, doctorId)] ?? const <Leave>[])
            .where(
              (leave) => isSameDay(leave.from, from) && isSameDay(leave.to, to),
            )
            .firstOrNull;

    // A previous POST can have succeeded even if its follow-up GET failed.
    final existing = matching(await _workspace.load());
    if (existing != null) return existing;
    await _writer.send(
      branchId,
      '/branches/$branchId/doctors/$doctorId/exceptions',
      method: 'POST',
      data: {
        'kind': 'leave',
        'from': DoctorModel.dateToApi(from),
        'to': DoctorModel.dateToApi(to),
      },
    );
    _workspace.invalidate();
    final refreshed = await _workspace.load(refresh: true);
    _workspace.markDraft(branchId);
    return matching(refreshed) ??
        (throw const FormatException('Saved leave missing from bootstrap'));
  }

  @override
  Future<void> deleteLeave(String branchId, String leaveId) async {
    final snapshot = await _workspace.load();
    final leave = snapshot.leaves.entries
        .where((entry) => entry.key.$1 == branchId)
        .expand((entry) => entry.value)
        .where((leave) => leave.id == leaveId)
        .firstOrNull;
    if (leave == null) throw const ApiException(statusCode: 404);
    await _writer.send(
      branchId,
      '/branches/$branchId/doctors/${leave.doctorId}/exceptions',
      method: 'DELETE',
      data: {'exceptionId': int.parse(leaveId)},
    );
    _workspace
      ..removeLeave(branchId, leave)
      ..markDraft(branchId);
  }

  Future<DoctorProfile> _doctor(String branchId, String doctorId) async =>
      (await catalogue(branchId)).doctor(doctorId) ??
      (throw const ApiException(statusCode: 404));

  void _updateDoctor(
    String branchId,
    String doctorId,
    DoctorProfile Function(DoctorProfile) update, {
    required bool draft,
  }) => _workspace.updateCatalogue(
    branchId,
    (current) => current.copyWith(
      doctors: [
        for (final doctor in current.doctors)
          doctor.id == doctorId ? update(doctor) : doctor,
      ],
    ),
    draft: draft,
  );

  List<Appointment> _upcoming(
    ClinicWorkspace snapshot,
    String branchId,
    String doctorId,
  ) {
    final now = _clock.now();
    return [
      for (final item in snapshot.appointments)
        if (item.branchId == branchId &&
            item.doctorId == doctorId &&
            item.status == AppointmentStatus.confirmed &&
            !item.at.isBefore(now))
          item,
    ]..sort((a, b) => a.at.compareTo(b.at));
  }

  static String _id(Map<String, Object?> response) => switch (response) {
    {'id': final int id} => id.toString(),
    _ => throw const FormatException('Catalogue response is missing its id'),
  };
}
