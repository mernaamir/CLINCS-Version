import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/network/api_session.dart';
import 'package:urclinic_clinic_app/core/network/clinic_api.dart';
import 'package:urclinic_clinic_app/features/appointments/data/models/appointment_model.dart';
import 'package:urclinic_clinic_app/features/appointments/data/models/doctor_model.dart';
import 'package:urclinic_clinic_app/features/appointments/data/models/profile_model.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/branches/data/models/branch_model.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/offers/data/models/ad_request_model.dart';
import 'package:urclinic_clinic_app/features/offers/data/models/offer_model.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/clinic_workspace.dart';

final class WorkspaceRemoteDataSource {
  WorkspaceRemoteDataSource(this._api, this._session);

  final ClinicApi _api;
  final ApiSession _session;
  ApiCredential? _credential;
  ClinicWorkspace? _snapshot;
  Future<ClinicWorkspace>? _pending;
  Map<String, ({String? previousVersion, Appointment saved})>?
  _attendanceDuringLoad;
  final _branchWrites = <String, ({String current, Set<String> superseded})>{};
  final _adReceipts = <String, Map<String, AdRequest>>{};

  ApiCredential? get credential => _session.credential;

  Future<ClinicWorkspace> load({bool refresh = false}) async {
    final active = credential;
    if (!identical(active, _credential)) clear();
    if (active == null) throw const ApiException(statusCode: 401);
    _credential = active;

    final pending = _pending;
    if (pending != null) return pending;
    final snapshot = _snapshot;
    if (!refresh && snapshot != null) return snapshot;

    late final Future<ClinicWorkspace> request;
    final attendanceWrites = _attendanceDuringLoad =
        <String, ({String? previousVersion, Appointment saved})>{};
    request = _fetch()
        .then<ClinicWorkspace>((result) {
          if (!identical(credential, active)) {
            throw const ApiException(statusCode: 401);
          }
          if (!identical(_pending, request)) return load();
          final withAttendance = attendanceWrites.isEmpty
              ? result
              : result.copyWith(
                  appointments: List.unmodifiable(
                    result.appointments.map((appointment) {
                      final write = attendanceWrites[appointment.id];
                      return write != null &&
                              appointment.version == write.previousVersion
                          ? write.saved
                          : appointment;
                    }),
                  ),
                );
          final merged = _withBranchRevisions(withAttendance);
          _snapshot = merged;
          return merged;
        })
        .whenComplete(() {
          if (identical(_pending, request)) {
            _pending = null;
            _attendanceDuringLoad = null;
          }
        });
    _pending = request;
    return request;
  }

  /// One appointment of the snapshot, as the last load saw it.
  Future<Appointment> appointment(String id) async {
    for (final appointment in (await load()).appointments) {
      if (appointment.id == id) return appointment;
    }
    throw const ApiException(statusCode: 404);
  }

  /// Puts a changed appointment in the snapshot, so every view sees it.
  void replaceAppointment(Appointment appointment) => _update(
    (appointments) => [
      for (final a in appointments) a.id == appointment.id ? appointment : a,
    ],
  );

  /// Keep an attendance receipt if an overlapping bootstrap still echoes
  /// the revision that the write replaced.
  void recordAttendanceWrite(Appointment before, Appointment saved) {
    _attendanceDuringLoad?[saved.id] = (
      previousVersion: before.version,
      saved: saved,
    );
    replaceAppointment(saved);
  }

  /// Uses the receipt when the confirmed booking is absent from bootstrap.
  Appointment recordPhoneBooking(Appointment booking) {
    final snapshot = _snapshot;
    if (snapshot == null) return booking;
    for (final saved in snapshot.phoneBookings) {
      if (saved.id == booking.id) return saved;
    }
    _snapshot = snapshot.copyWith(
      phoneBookings: List.unmodifiable([...snapshot.phoneBookings, booking]),
    );
    return booking;
  }

  /// Takes a released phone booking out of the snapshot.
  void removePhoneBooking(String id) {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    _snapshot = snapshot.copyWith(
      phoneBookings: List.unmodifiable([
        for (final booking in snapshot.phoneBookings)
          if (booking.id != id) booking,
      ]),
    );
  }

  void removeBlockedStart(String branchId, String id) {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    _snapshot = snapshot.copyWith(
      blocked: List.unmodifiable(
        snapshot.blocked.where(
          (slot) => slot.branchId != branchId || slot.id != id,
        ),
      ),
    );
  }

  /// One branch of the snapshot, as the last load saw it.
  Future<Branch> branch(String id) async {
    for (final branch in (await load()).clinic.branches) {
      if (branch.id == id) return branch;
    }
    throw const ApiException(statusCode: 404);
  }

  /// A bootstrap read can briefly echo the revision that a write replaced.
  /// Keep the write's confirmed revision until bootstrap reports a different one.
  void recordBranchWrite(Branch before, String version) {
    final previous = _branchWrites[before.id];
    _branchWrites[before.id] = (
      current: version,
      superseded: {
        if (previous != null && previous.current == before.version)
          ...previous.superseded,
        ?before.version,
      }..remove(version),
    );
    final branch = _snapshot?.clinic.branches
        .where((branch) => branch.id == before.id)
        .firstOrNull;
    if (branch != null) replaceBranch(branch.copyWith(version: version));
  }

  ClinicWorkspace _withBranchRevisions(ClinicWorkspace snapshot) {
    if (_branchWrites.isEmpty) return snapshot;
    final clinic = snapshot.clinic;
    return snapshot.copyWith(
      clinic: ClinicBranches(
        clinicName: clinic.clinicName,
        version: clinic.version,
        branches: List.unmodifiable(clinic.branches.map(_mergeBranchRevision)),
      ),
    );
  }

  Branch _mergeBranchRevision(Branch branch) {
    final write = _branchWrites[branch.id];
    if (write == null || branch.version == write.current) return branch;
    if (write.superseded.contains(branch.version)) {
      return branch.copyWith(version: write.current);
    }
    _branchWrites.remove(branch.id);
    return branch;
  }

  /// Puts a changed branch in the snapshot, so every view sees it.
  void replaceBranch(Branch branch) {
    if (_snapshot case final snapshot?) {
      replaceClinic(snapshot.clinic.replace(branch));
    }
  }

  /// Puts the changed clinic (its name, its branches) in the snapshot.
  void replaceClinic(ClinicBranches clinic) {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    _snapshot = snapshot.copyWith(clinic: clinic);
  }

  /// One branch's «ملف العيادة», as the last load saw it.
  Future<ProfileData> profile(String branchId, {bool refresh = false}) async =>
      (await load(refresh: refresh)).profiles[branchId] ??
      (throw const ApiException(statusCode: 404));

  /// Puts a saved profile in the snapshot.
  void replaceProfile(String branchId, BranchProfile profile) {
    final snapshot = _snapshot;
    final data = snapshot?.profiles[branchId];
    if (snapshot == null || data == null) return;
    _snapshot = snapshot.copyWith(
      profiles: Map.unmodifiable({
        ...snapshot.profiles,
        branchId: data.copyWith(profile: profile),
      }),
    );
  }

  void updateCatalogue(
    String branchId,
    Catalogue Function(Catalogue) update, {
    required bool draft,
  }) {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    final catalogue = update(snapshot.catalogueOf(branchId));
    _snapshot = snapshot.copyWith(
      departments: {...snapshot.departments, branchId: catalogue.specialities},
      doctors: {...snapshot.doctors, branchId: catalogue.doctors},
    );
    if (draft) markDraft(branchId);
  }

  void markDraft(String branchId) {
    final branch = _snapshot?.clinic.branches
        .where((branch) => branch.id == branchId)
        .firstOrNull;
    if (branch != null) replaceBranch(branch.copyWith(hasChanges: true));
  }

  void updateOffers(String branchId, List<Offer> Function(List<Offer>) update) {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    _snapshot = snapshot.copyWith(
      offers: {
        ...snapshot.offers,
        branchId: List.unmodifiable(
          update(snapshot.offers[branchId] ?? const []),
        ),
      },
    );
    markDraft(branchId);
  }

  void recordAdReceipt(String branchId, AdRequest request) {
    (_adReceipts[branchId] ??= {})[request.id] = request;
  }

  Future<AdHistory> adHistory(String branchId) async {
    final snapshot = await load(refresh: true);
    final history =
        snapshot.adHistories[branchId] ?? const AdHistory(incomplete: true);
    final receipts = _adReceipts[branchId];
    if (receipts == null) return history;
    for (final request in history.requests) {
      receipts.remove(request.id);
    }
    return AdHistory(
      requests: List.unmodifiable([
        ...receipts.values.toList().reversed,
        ...history.requests,
      ]),
      incomplete: history.incomplete,
    );
  }

  void removeLeave(String branchId, Leave leave) {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    final key = (branchId, leave.doctorId);
    _snapshot = snapshot.copyWith(
      leaves: {
        ...snapshot.leaves,
        key: (snapshot.leaves[key] ?? const <Leave>[])
            .where((item) => item.id != leave.id)
            .toList(),
      },
    );
  }

  /// The snapshot is out of date: the next load asks the server again.
  void invalidate() {
    _snapshot = null;
    _pending = null;
    _attendanceDuringLoad = null;
  }

  void _update(List<Appointment> Function(List<Appointment>) change) {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    _snapshot = snapshot.copyWith(
      appointments: List.unmodifiable(change(snapshot.appointments)),
    );
  }

  void clear() {
    _credential = null;
    _branchWrites.clear();
    _adReceipts.clear();
    invalidate();
  }

  Future<ClinicWorkspace> _fetch() async {
    final response = await _api.request<Map<String, Object?>>(
      '/bootstrap',
      method: 'GET',
    );
    if (response
        case final Map<String, Object?> body &&
            {
              'account': final Object? account,
              'branches': final List<Object?> branches,
              'appointments': final List<Object?> appointments,
            }) {
      final doctorRows = _items(body['doctors']);
      final doctorNames = {
        for (final row in [..._items(body['formerDoctors']), ...doctorRows])
          if (row case {'id': final int id, 'name': final Object? name})
            id: BranchModel.bilingual(name),
      };
      final rows = [
        for (final branch in branches)
          if (branch
              case {'id': final int id} && final Map<String, Object?> row)
            (id: id, row: row),
      ];
      final departments = {
        for (final (:id, :row) in rows)
          id: ProfileModel.specialities(_map(row['profile'])['departments']),
      };
      final doctors = <String, List<DoctorProfile>>{};
      final leaves = <(String, String), List<Leave>>{};
      final timeOverrides = <(String, String), Map<DateTime, WeekDay>>{};
      for (final row in doctorRows) {
        if (row
            case {'id': int(), 'branchId': final int branchId} &&
                final Map<String, Object?> doctorRow) {
          final doctor = DoctorModel.fromApi(
            doctorRow,
            departments[branchId] ?? const [],
          );
          final branch = branchId.toString();
          final key = (branch, doctor.id);
          final exceptions = doctorRow['exceptions'];
          (doctors[branch] ??= []).add(doctor);
          leaves[key] = DoctorModel.leavesFromApi(doctor.id, exceptions);
          final overrides = DoctorModel.timeOverridesFromApi(exceptions);
          if (overrides.isNotEmpty) timeOverrides[key] = overrides;
        }
      }
      final specialities = {
        for (final MapEntry(key: branchId, value: list) in departments.entries)
          for (final speciality in list)
            (branchId, int.parse(speciality.id)): speciality.name,
      };
      final blocked = _items(body['blocked']);
      final offers = <String, List<Offer>>{};
      if (body['offers'] case final List<Object?> items) {
        for (final item in items) {
          if (item case {'branchId': final int id}) {
            final offer = OfferModel.fromApi(item);
            if (offer != null) (offers[id.toString()] ??= []).add(offer);
          }
        }
      } else {
        for (final (:id, :row) in rows) {
          offers[id.toString()] = _items(
            row['offers'],
          ).map(OfferModel.fromApi).whereType<Offer>().toList();
        }
      }
      final blank = ProfileData(
        profile: const BranchProfile(),
        logo: ProfileModel.logo(null, _map(account)['logo']),
        governorates: ProfileModel.governorates(body['governorates']),
        insurers: ProfileModel.insurers(body['insurance']),
      );
      return ClinicWorkspace(
        clinic: BranchModel.clinicFromApi(account, branches),
        appointments: List.unmodifiable([
          for (final appointment in appointments)
            AppointmentModel.fromApi(
              appointment,
              doctors: doctorNames,
              specialities: specialities,
            ),
        ]),
        phoneBookings: List.unmodifiable(
          blocked
              .map(
                (slot) => AppointmentModel.phoneBookingFromApi(
                  slot,
                  doctors: doctorNames,
                  specialities: specialities,
                ),
              )
              .whereType<Appointment>(),
        ),
        blocked: List.unmodifiable(
          blocked.map(_blockedStart).whereType<BlockedStart>(),
        ),
        newBookings: Set.unmodifiable(
          _items(
            body['newBookings'],
          ).whereType<int>().map((id) => id.toString()),
        ),
        hasEmergencies: _items(body['emergencies']).isNotEmpty,
        profiles: Map.unmodifiable({
          for (final (:id, :row) in rows)
            id.toString(): ProfileData(
              profile: ProfileModel.fromApi(row),
              logo: ProfileModel.logo(row['logo'], _map(account)['logo']),
              branchLogo: ProfileModel.logo(row['logo'], null),
              governorates: blank.governorates,
              insurers: blank.insurers,
            ),
        }),
        departments: Map.unmodifiable({
          for (final MapEntry(:key, :value) in departments.entries)
            key.toString(): value,
        }),
        doctors: Map.unmodifiable(
          doctors.map(
            (id, list) => MapEntry(id, List<DoctorProfile>.unmodifiable(list)),
          ),
        ),
        leaves: Map.unmodifiable(
          leaves.map(
            (key, list) => MapEntry(key, List<Leave>.unmodifiable(list)),
          ),
        ),
        timeOverrides: Map.unmodifiable(timeOverrides),
        offers: Map.unmodifiable(
          offers.map(
            (id, items) => MapEntry(id, List<Offer>.unmodifiable(items)),
          ),
        ),
        adHistories: AdRequestModel.histories(
          body['adRequests'],
          rows.map((row) => row.id.toString()),
        ),
        blankProfile: blank,
      );
    }
    throw const FormatException('Invalid clinic workspace response');
  }

  /// Legacy blocks may omit the slot details, but still count for the day.
  static BlockedStart? _blockedStart(Object? value) {
    if (value
        case final Map<String, Object?> row &&
            {'branchId': final int branch, 'day': final String day}
        when row['patient'] == null) {
      final date = DateTime.tryParse(day);
      if (date == null || DoctorModel.dateToApi(date) != day) return null;
      final at = switch (row['time']) {
        final String time when _timePattern.hasMatch(time) => DateTime.tryParse(
          '${day}T$time',
        ),
        _ => null,
      };
      return (
        branchId: branch.toString(),
        date: date,
        id: switch (row['id']) {
          final int id when id > 0 => id.toString(),
          _ => null,
        },
        doctorId: switch (row['doctorId']) {
          final int id => id.toString(),
          _ => null,
        },
        at: at,
      );
    }
    return null;
  }

  static final _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  static List<Object?> _items(Object? value) =>
      value is List<Object?> ? value : const [];

  static Map<String, Object?> _map(Object? value) =>
      value is Map<String, Object?> ? value : const {};
}
