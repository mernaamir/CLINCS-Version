part of 'fake_appointment_data_source.dart';

/// The catalogue side of [FakeAppointmentDataSource]: specialities and
/// their services, doctors, weekly starts and leave (R21–R26, R40).
///
/// ASSUMPTION(api): the server keeps a draft per branch and publishes it
/// with «حدّث وانشر»; the mock keeps one copy, the one the clinic saved,
/// and Schedule reads it at once (docs/api/catalogue.md, STATUS D-043).
mixin _FakeCatalogue implements CatalogueRemoteDataSource {
  Clock get _clock;

  Future<_Branch> _branch(String branchId);

  int _ids = 0;

  String _newId(String prefix) => '$prefix-new-${++_ids}';

  static Never _conflict(String code) =>
      throw ApiException(statusCode: 409, code: code);

  @override
  Future<Catalogue> catalogue(String branchId) async {
    final branch = await _branch(branchId);
    return Catalogue(
      specialities: List.unmodifiable(branch.specialities),
      doctors: [for (final d in branch.doctors) d.profile],
    );
  }

  @override
  Future<Speciality> addSpeciality(String branchId, LocalizedName name) async {
    final branch = await _branch(branchId);
    final speciality = Speciality(id: _newId('s'), name: name);
    branch.specialities.add(speciality);
    return speciality;
  }

  @override
  Future<void> deleteSpeciality(String branchId, String specialityId) async {
    final branch = await _branch(branchId);
    if (branch.doctors.any((d) => d.profile.isIn(specialityId))) {
      _conflict('speciality_has_doctors');
    }
    branch.specialities.removeWhere((s) => s.id == specialityId);
  }

  int _specialityIndex(_Branch branch, String specialityId) {
    final index = branch.specialities.indexWhere((s) => s.id == specialityId);
    if (index < 0) {
      throw const ApiException(statusCode: 404, code: 'speciality_not_found');
    }
    return index;
  }

  @override
  Future<Service> addService(
    String branchId,
    String specialityId,
    LocalizedName name,
  ) async {
    final branch = await _branch(branchId);
    final index = _specialityIndex(branch, specialityId);
    final service = Service(id: _newId('v'), name: name);
    final speciality = branch.specialities[index];
    branch.specialities[index] = speciality.copyWith(
      services: [...speciality.services, service],
    );
    return service;
  }

  @override
  Future<void> deleteService(
    String branchId,
    String specialityId,
    String serviceId,
  ) async {
    final branch = await _branch(branchId);
    final index = _specialityIndex(branch, specialityId);
    final speciality = branch.specialities[index];
    branch.specialities[index] = speciality.copyWith(
      services: [
        for (final s in speciality.services)
          if (s.id != serviceId) s,
      ],
    );
    // Doctors stop giving it.
    for (final d in branch.doctors) {
      d.profile = d.profile.copyWith(
        memberships: [
          for (final m in d.profile.memberships)
            m.specialityId == specialityId
                ? Membership(
                    specialityId: specialityId,
                    serviceIds: [
                      for (final id in m.serviceIds)
                        if (id != serviceId) id,
                    ],
                  )
                : m,
        ],
      );
    }
  }

  @override
  Future<DoctorProfile> saveDoctorProfile(
    String branchId,
    DoctorProfile doctor,
  ) async {
    final branch = await _branch(branchId);
    if (doctor.id.isEmpty) {
      final saved = doctor.copyWith(id: _newId('d'), week: emptyWeek);
      branch.doctors.add(
        _DoctorData(
          profile: saved,
          leaves: [],
          specialities: branch.specialities,
        ),
      );
      return saved;
    }
    final existing = branch.doctor(doctor.id);
    return existing.profile = doctor.copyWith(week: existing.profile.week);
  }

  @override
  Future<String?> uploadDoctorPhoto(
    String branchId,
    String doctorId,
    ImageUpload image,
  ) async {
    final branch = await _branch(branchId);
    return branch.doctor(doctorId).profile.photoUrl;
  }

  @override
  Future<void> link(
    String branchId,
    String doctorId,
    Membership membership,
  ) async {
    final branch = await _branch(branchId);
    final doctor = branch.doctor(doctorId);
    if (doctor.profile.isIn(membership.specialityId)) {
      _conflict('already_in_speciality');
    }
    doctor.profile = doctor.profile.copyWith(
      memberships: [...doctor.profile.memberships, membership],
    );
  }

  @override
  Future<void> unlink(
    String branchId,
    String doctorId,
    String specialityId,
  ) async {
    final branch = await _branch(branchId);
    final doctor = branch.doctor(doctorId);
    // R23: only while another membership remains; bookings stay.
    if (doctor.profile.memberships.length < 2) _conflict('last_speciality');
    doctor.profile = doctor.profile.copyWith(
      memberships: [
        for (final m in doctor.profile.memberships)
          if (m.specialityId != specialityId) m,
      ],
    );
  }

  List<Appointment> _upcoming(_Branch branch, String doctorId) {
    final now = _clock.now();
    return [
      for (final a in branch.items)
        if (a.doctorId == doctorId &&
            a.status == AppointmentStatus.confirmed &&
            !a.at.isBefore(now))
          a,
    ]..sort((a, b) => a.at.compareTo(b.at));
  }

  @override
  Future<List<Appointment>> upcoming(String branchId, String doctorId) async =>
      _upcoming(await _branch(branchId), doctorId);

  @override
  Future<void> deleteDoctor(String branchId, String doctorId) async {
    final branch = await _branch(branchId);
    branch.doctor(doctorId);
    if (_upcoming(branch, doctorId).isNotEmpty) {
      _conflict('doctor_has_bookings');
    }
    branch.doctors.removeWhere((d) => d.profile.id == doctorId);
    branch.closed.removeWhere((c) => c.doctorId == doctorId);
  }

  @override
  Future<void> saveWeek(String branchId, String doctorId, Week week) async {
    final doctor = (await _branch(branchId)).doctor(doctorId);
    doctor.profile = doctor.profile.copyWith(week: week);
  }

  @override
  Future<List<Leave>> leaves(String branchId, String doctorId) async {
    final doctor = (await _branch(branchId)).doctor(doctorId);
    final today = dateOnly(_clock.now());
    return [
      for (final l in doctor.leaves)
        if (!l.to.isBefore(today)) l,
    ]..sort((a, b) => a.from.compareTo(b.from));
  }

  @override
  Future<Leave> addLeave(
    String branchId,
    String doctorId,
    DateTime from,
    DateTime to,
  ) async {
    final doctor = (await _branch(branchId)).doctor(doctorId);
    if (to.isBefore(from)) {
      throw const ApiException(statusCode: 422, code: 'leave_dates');
    }
    final leave = Leave(
      id: _newId('l'),
      doctorId: doctorId,
      from: dateOnly(from),
      to: dateOnly(to),
    );
    doctor.leaves.add(leave);
    return leave;
  }

  @override
  Future<void> deleteLeave(String branchId, String leaveId) async {
    final branch = await _branch(branchId);
    for (final d in branch.doctors) {
      d.leaves.removeWhere((l) => l.id == leaveId);
    }
  }
}
