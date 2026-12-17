import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/appointment_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/catalogue_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/patient_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/profile_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/schedule_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/timetable_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/patient.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/domain/services/publish_check.dart';

part 'fake_catalogue.dart';
part 'fake_profile.dart';

/// One in-memory store for Today, Schedule, All appointments, Patients and
/// the catalogue (specialities, doctors, times, leave) and the branch
/// profile, so a change made in
/// one shows in the others. Today's appointments come from
/// `assets/mock/appointments.json` as minutes from the current half hour;
/// specialities, doctors, their weekday starts, leave and later bookings
/// from `assets/mock/schedule.json` as days from today.
///
/// ASSUMPTION(api): field names and values are ours; the backend contract
/// does not exist yet (docs/api/appointments.md, docs/api/schedule.md,
/// docs/api/catalogue.md).
final class FakeAppointmentDataSource
    with _FakeCatalogue, _FakeProfile
    implements
        AppointmentRemoteDataSource,
        ScheduleRemoteDataSource,
        PatientRemoteDataSource,
        TimetableRemoteDataSource {
  FakeAppointmentDataSource({
    required Clock clock,
    AssetBundle? bundle,
    this.latency = const Duration(milliseconds: 600),
  }) : _clock = clock,
       _bundle = bundle ?? rootBundle;

  static const asset = 'assets/mock/appointments.json';
  static const scheduleAsset = 'assets/mock/schedule.json';

  @override
  final Clock _clock;
  @override
  final AssetBundle _bundle;
  @override
  final Duration latency;

  Map<String, _Branch>? _branches;
  int _phoneCount = 0;

  /// The [Week] order: Sunday first.
  static const _weekdays = ['sun', 'mon', 'tue', 'wed', 'thu', 'fri', 'sat'];

  Future<Map<String, _Branch>> _load() async => _branches ??= _parse(
    await _bundle.loadString(asset),
    await _bundle.loadString(scheduleAsset),
  );

  Map<String, _Branch> _parse(String today, String schedule) {
    final now = _clock.now();
    // The half hour that has begun: slots fall on :00 and :30.
    final base = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute < 30 ? 0 : 30,
    );
    final day0 = dateOnly(now);
    final todayJson =
        (jsonDecode(today) as Map<String, Object?>)['branches']!
            as Map<String, Object?>;
    final scheduleJson =
        (jsonDecode(schedule) as Map<String, Object?>)['branches']!
            as Map<String, Object?>;

    DateTime when(Map<String, Object?> json) {
      final day = json['day'] as int? ?? 0;
      final offset = json['offset_minutes'] as int?;
      if (offset != null) {
        return base.add(Duration(days: day, minutes: offset));
      }
      final (h, m) = _hm(json['time']! as String);
      return DateTime(day0.year, day0.month, day0.day + day, h, m);
    }

    final branches = <String, _Branch>{};
    for (final id in {...todayJson.keys, ...scheduleJson.keys}) {
      final t = todayJson[id] as Map<String, Object?>?;
      final s = scheduleJson[id] as Map<String, Object?>?;
      final specialities = [
        for (final raw in (s?['specialities'] as List<Object?>?) ?? const [])
          _speciality(raw! as Map<String, Object?>),
      ];
      final doctors = [
        for (final raw in (s?['doctors'] as List<Object?>?) ?? const [])
          _doctor(raw! as Map<String, Object?>, specialities, day0),
      ];
      LocalizedName doctorName(String? doctorId) =>
          doctors
              .where((d) => d.doctor.id == doctorId)
              .firstOrNull
              ?.doctor
              .name ??
          const LocalizedName(ar: '', en: '');
      final items = [
        for (final raw in (t?['appointments'] as List<Object?>?) ?? const [])
          _appointment(id, raw! as Map<String, Object?>, when, doctorName),
        for (final raw in (s?['bookings'] as List<Object?>?) ?? const [])
          _appointment(id, raw! as Map<String, Object?>, when, doctorName),
      ];
      branches[id] = _Branch(
        specialities: specialities,
        doctors: doctors,
        items: items,
        closed: [
          for (final raw in (s?['closed'] as List<Object?>?) ?? const [])
            (
              doctorId: (raw! as Map<String, Object?>)['doctor_id']! as String,
              at: when(raw as Map<String, Object?>),
            ),
        ],
        takenOnSave: [
          for (final raw in (s?['taken_on_save'] as List<Object?>?) ?? const [])
            _appointment(
              id,
              {
                ...raw! as Map<String, Object?>,
                'id':
                    'a-elsewhere-${(raw as Map<String, Object?>)['doctor_id']}',
                'source': 'app',
              },
              when,
              doctorName,
            ),
        ],
      );
    }
    return branches;
  }

  static (int, int) _hm(String time) {
    final parts = time.split(':');
    return (int.parse(parts[0]), int.parse(parts[1]));
  }

  static LocalizedName _name(Object? json) {
    final map = json! as Map<String, Object?>;
    return LocalizedName(ar: map['ar']! as String, en: map['en']! as String);
  }

  static Speciality _speciality(Map<String, Object?> json) => Speciality(
    id: json['id']! as String,
    name: _name(json['name']),
    services: [
      for (final raw in json['services']! as List<Object?>)
        Service(
          id: (raw! as Map<String, Object?>)['id']! as String,
          name: _name((raw as Map<String, Object?>)['name']),
        ),
    ],
  );

  _DoctorData _doctor(
    Map<String, Object?> json,
    List<Speciality> specialities,
    DateTime day0,
  ) {
    final id = json['id']! as String;
    final week = json['week']! as Map<String, Object?>;
    DateTime date(Object? days) =>
        DateTime(day0.year, day0.month, day0.day + (days! as int));
    WeekDay weekDay(String key) {
      final starts = [
        for (final t in (week[key] as List<Object?>?) ?? const [])
          _minutes(t! as String),
      ]..sort();
      return WeekDay(working: starts.isNotEmpty, starts: starts);
    }

    return _DoctorData(
      profile: DoctorProfile(
        id: id,
        name: _name(json['name']),
        gender: Gender.values.byName(json['gender']! as String),
        title: _name(json['title']),
        bio: _name(json['bio']),
        instagram: json['instagram'] as String? ?? '',
        certificates: [
          for (final c in (json['certificates'] as List<Object?>?) ?? const [])
            _name(c),
        ],
        memberships: [
          for (final raw in json['memberships']! as List<Object?>)
            Membership(
              specialityId:
                  (raw! as Map<String, Object?>)['speciality_id']! as String,
              serviceIds: [
                for (final v
                    in (raw as Map<String, Object?>)['services']!
                        as List<Object?>)
                  v! as String,
              ],
            ),
        ],
        week: [for (final key in _weekdays) weekDay(key)],
      ),
      leaves: [
        for (final raw in (json['leaves'] as List<Object?>?) ?? const [])
          Leave(
            id: (raw! as Map<String, Object?>)['id']! as String,
            doctorId: id,
            from: date((raw as Map<String, Object?>)['from_day']),
            to: date(raw['to_day']),
          ),
      ],
      specialities: specialities,
    );
  }

  static int _minutes(String time) {
    final (h, m) = _hm(time);
    return h * 60 + m;
  }

  Appointment _appointment(
    String branchId,
    Map<String, Object?> json,
    DateTime Function(Map<String, Object?>) when,
    LocalizedName Function(String?) doctorName,
  ) {
    final birth = json['birth_date'] as String?;
    final doctorId = json['doctor_id'] as String?;
    return Appointment(
      id: json['id']! as String,
      branchId: branchId,
      number: json['number'] as int?,
      at: when(json),
      status: AppointmentStatus.values.byName(
        json['status'] as String? ?? 'confirmed',
      ),
      source: json['source'] == 'phone'
          ? AppointmentSource.phone
          : AppointmentSource.app,
      patientName: json['patient_name']! as String,
      birthDate: birth == null ? null : DateTime.parse(birth),
      gender: switch (json['gender']) {
        'male' => Gender.male,
        'female' => Gender.female,
        _ => null,
      },
      holderName: json['holder_name'] as String?,
      holderRelation: json['holder_relation'] as String?,
      phone: json['phone'] as String?,
      doctorId: doctorId,
      // The mock carries Arabic names only (STATUS D-034).
      doctorName: switch (json['doctor_name']) {
        final String name => LocalizedName(ar: name, en: name),
        _ => doctorName(doctorId),
      },
      speciality: LocalizedName(
        ar: json['speciality']! as String,
        en: json['speciality']! as String,
      ),
      answers: [
        for (final a in (json['answers'] as List<Object?>?) ?? const [])
          MedicalAnswer(
            question: (a! as Map<String, Object?>)['question']! as String,
            yes: (a as Map<String, Object?>)['yes']! as bool,
          ),
      ],
      reports: [
        for (final r in (json['reports'] as List<Object?>?) ?? const [])
          MedicalReport(
            title: (r! as Map<String, Object?>)['title']! as String,
            kind: (r as Map<String, Object?>)['kind']! as String,
          ),
      ],
    );
  }

  @override
  Future<_Branch> _branch(String branchId) async {
    final branches = await _load();
    await Future<void>.delayed(latency);
    // A branch the mock has nothing for (a new one) starts empty and keeps
    // what the clinic adds to it.
    return branches.putIfAbsent(branchId, _Branch.empty);
  }

  // ---- Today

  @override
  Future<DaySchedule> today(String branchId, {bool refresh = false}) async {
    final branch = await _branch(branchId);
    final now = _clock.now();
    return DaySchedule(
      appointments: [
        for (final a in branch.items)
          if (isSameDay(a.at, now)) a,
      ]..sort((a, b) => a.at.compareTo(b.at)),
      closedSlots: branch.closed.where((c) => isSameDay(c.at, now)).length,
    );
  }

  Future<Appointment> _update(
    String id,
    Appointment Function(Appointment a) change,
  ) async {
    final branches = await _load();
    await Future<void>.delayed(latency);
    for (final branch in branches.values) {
      final index = branch.items.indexWhere((a) => a.id == id);
      if (index < 0) continue;
      return branch.items[index] = change(branch.items[index]);
    }
    throw const ApiException(statusCode: 404, code: 'appointment_not_found');
  }

  @override
  Future<Appointment> setAttendance(String id, AppointmentStatus status) =>
      _update(id, (a) => a.copyWith(status: status));

  @override
  Future<Appointment> cancel(String id, String reason) => _update(
    id,
    (a) =>
        a.copyWith(status: AppointmentStatus.cancelled, cancelReason: reason),
  );

  @override
  Future<void> openPhoneSlot(String id) async {
    final branches = await _load();
    await Future<void>.delayed(latency);
    for (final branch in branches.values) {
      final before = branch.items.length;
      branch.items.removeWhere((a) => a.id == id && a.isPhone);
      if (branch.items.length < before) return;
    }
    throw const ApiException(statusCode: 404, code: 'appointment_not_found');
  }

  // ---- Schedule

  @override
  Future<List<Doctor>> doctors(String branchId) async => [
    for (final d in (await _branch(branchId)).doctors) d.doctor,
  ];

  @override
  Future<List<DoctorDay>> days(
    String branchId,
    String doctorId,
    DateTime from,
    int count,
  ) async {
    final branch = await _branch(branchId);
    final doctor = branch.doctor(doctorId);
    final now = _clock.now();
    final today = dateOnly(now);
    return [
      for (var i = 0; i < count; i++)
        _day(
          branch,
          doctor,
          DateTime(from.year, from.month, from.day + i),
          today,
          now,
        ),
    ];
  }

  /// What [doctor] has on [date]: the kind of day and, when they work, the
  /// bookings, closed starts and every start in order.
  ({
    DayKind kind,
    List<Appointment> booked,
    List<Appointment> cancelled,
    List<DateTime> closed,
    List<DateTime> starts,
  })
  _doctorDay(
    _Branch branch,
    _DoctorData doctor,
    DateTime date,
    DateTime today,
  ) {
    const none = (
      kind: DayKind.leave,
      booked: <Appointment>[],
      cancelled: <Appointment>[],
      closed: <DateTime>[],
      starts: <DateTime>[],
    );
    // Leave wins over the weekdays (R21).
    if (doctor.leaves.any((l) => l.covers(date))) return none;
    bool sameDoctorDay(String? id, DateTime at) =>
        id == doctor.doctor.id && isSameDay(at, date);
    final booked = [
      for (final a in branch.items)
        if (a.status != AppointmentStatus.cancelled &&
            sameDoctorDay(a.doctorId, a.at))
          a,
    ];
    final cancelled = [
      for (final a in branch.items)
        if (a.status == AppointmentStatus.cancelled &&
            sameDoctorDay(a.doctorId, a.at))
          a,
    ];
    final closed = [
      for (final c in branch.closed)
        if (sameDoctorDay(c.doctorId, c.at)) c.at,
    ];
    final weekDay = doctor.profile.week[weekIndexOf(date)];
    final starts = <DateTime>{
      if (weekDay.working)
        for (final m in weekDay.starts)
          DateTime(date.year, date.month, date.day, 0, m),
      for (final a in booked) a.at,
      ...closed,
    }.toList()..sort();
    return (
      kind: starts.isEmpty ? DayKind.off : DayKind.working,
      booked: booked,
      cancelled: cancelled,
      closed: closed,
      starts: starts,
    );
  }

  DoctorDay _day(
    _Branch branch,
    _DoctorData doctor,
    DateTime date,
    DateTime today,
    DateTime now,
  ) {
    final day = _doctorDay(branch, doctor, date, today);
    if (day.kind != DayKind.working) {
      return DoctorDay(date: date, kind: day.kind);
    }
    return DoctorDay(
      date: date,
      kind: DayKind.working,
      slots: [
        for (final at in day.starts) _slot(at, day.booked, day.closed, now),
      ],
    );
  }

  Slot _slot(
    DateTime at,
    List<Appointment> booked,
    List<DateTime> closed,
    DateTime now,
  ) {
    final booking = booked.where((a) => a.at == at).firstOrNull;
    if (booking != null) {
      return Slot(
        at: at,
        kind: booking.isPhone ? SlotKind.phone : SlotKind.app,
        appointment: booking,
      );
    }
    if (closed.contains(at)) return Slot(at: at, kind: SlotKind.closed);
    return Slot(at: at, kind: at.isAfter(now) ? SlotKind.free : SlotKind.past);
  }

  // ---- All appointments

  @override
  Future<Timetable> day(
    String branchId,
    DateTime date, {
    bool refresh = false,
  }) async {
    final branch = await _branch(branchId);
    final now = _clock.now();
    final today = dateOnly(now);
    final day = DateTime(date.year, date.month, date.day);
    final perDoctor = {
      for (final d in branch.doctors)
        d.doctor.id: _doctorDay(branch, d, day, today),
    };
    // The distinct times entered by any doctor, cancelled ones included
    // so a freed cell keeps its struck-out name (R12).
    final times = <DateTime>{
      for (final d in perDoctor.values) ...d.starts,
      for (final d in perDoctor.values)
        for (final a in d.cancelled) a.at,
    }.toList()..sort();
    return Timetable(
      date: day,
      doctors: [for (final d in branch.doctors) d.doctor],
      rows: [
        for (final at in times)
          TimetableRow(
            at: at,
            cells: {
              for (final MapEntry(:key, :value) in perDoctor.entries)
                key: TimetableCell(
                  slots: [
                    if (value.starts.contains(at) ||
                        value.cancelled.any((a) => a.at == at))
                      _slot(at, value.booked, value.closed, now),
                  ],
                  cancelled: [
                    for (final a in value.cancelled)
                      if (a.at == at) a,
                  ],
                ),
            },
          ),
      ],
      closed: [
        for (final c in branch.closed)
          if (isSameDay(c.at, day))
            ClosedTime(doctor: branch.doctor(c.doctorId).doctor, at: c.at),
      ]..sort((a, b) => a.at.compareTo(b.at)),
    );
  }

  @override
  Future<List<Appointment>> range(
    String branchId,
    DateTime from,
    DateTime to, {
    bool refresh = false,
  }) async {
    final branch = await _branch(branchId);
    final first = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day + 1);
    return [
      for (final a in branch.items)
        if (!a.at.isBefore(first) && a.at.isBefore(end)) a,
    ]..sort((a, b) => a.at.compareTo(b.at));
  }

  // ---- Patients

  @override
  Future<List<Patient>> patients(
    String branchId, {
    bool refresh = false,
  }) async {
    final branch = await _branch(branchId);
    final byPatient = <String, List<Appointment>>{};
    for (final a in branch.items) {
      // Only people who booked through the app (R58).
      if (a.isPhone) continue;
      byPatient
          .putIfAbsent('${a.patientName}|${a.birthDate}|${a.phone}', () => [])
          .add(a);
    }
    return [
      for (final MapEntry(:key, :value) in byPatient.entries)
        Patient(
          id: key,
          name: value.first.patientName,
          gender: value.first.gender,
          birthDate: value.first.birthDate,
          phone: value.first.phone ?? '',
          holderName: value.first.holderName,
          holderRelation: value.first.holderRelation,
          bookings: value.length,
          lastAt: value.map((a) => a.at).reduce((a, b) => a.isAfter(b) ? a : b),
        ),
    ]..sort((a, b) => a.name.compareTo(b.name));
  }

  bool _taken(_Branch branch, String doctorId, DateTime at) =>
      branch.items.any(
        (a) =>
            a.doctorId == doctorId &&
            a.at == at &&
            a.status != AppointmentStatus.cancelled,
      ) ||
      branch.closed.any((c) => c.doctorId == doctorId && c.at == at);

  /// A start booked elsewhere while the form was open (R69): the mock
  /// books it from "another device" the first time it is saved.
  void _raceFor(_Branch branch, String doctorId, DateTime at) {
    final index = branch.takenOnSave.indexWhere(
      (a) => a.doctorId == doctorId && a.at == at,
    );
    if (index < 0) return;
    branch.items.add(branch.takenOnSave.removeAt(index));
    throw const ApiException(statusCode: 409, code: 'slot_taken');
  }

  @override
  Future<Appointment> bookPhone(PhoneBookingRequest request) async {
    final branch = await _branch(request.branchId);
    final doctor = branch.doctor(request.doctorId);
    if (_taken(branch, request.doctorId, request.at)) {
      throw const ApiException(statusCode: 409, code: 'slot_taken');
    }
    _raceFor(branch, request.doctorId, request.at);
    final booking = Appointment(
      id: 'p-${request.branchId}-new-${++_phoneCount}',
      branchId: request.branchId,
      at: request.at,
      status: AppointmentStatus.confirmed,
      source: AppointmentSource.phone,
      patientName: request.patientName,
      birthDate: request.birthDate,
      phone: request.phone,
      doctorId: request.doctorId,
      doctorName: doctor.doctor.name,
      speciality:
          request.speciality?.name ?? const LocalizedName(ar: '', en: ''),
    );
    branch.items.add(booking);
    return booking;
  }

  @override
  Future<void> closeSlot(String branchId, String doctorId, DateTime at) async {
    final branch = await _branch(branchId);
    if (_taken(branch, doctorId, at)) {
      throw const ApiException(statusCode: 409, code: 'slot_taken');
    }
    _raceFor(branch, doctorId, at);
    branch.closed.add((doctorId: doctorId, at: at));
  }

  @override
  Future<void> openClosedSlot(
    String branchId,
    String doctorId,
    DateTime at, {
    String? blockId,
  }) async {
    final branch = await _branch(branchId);
    final before = branch.closed.length;
    branch.closed.removeWhere((c) => c.doctorId == doctorId && c.at == at);
    if (branch.closed.length == before) {
      throw const ApiException(statusCode: 404, code: 'slot_not_found');
    }
  }
}

final class _DoctorData {
  _DoctorData({
    required this.profile,
    required this.leaves,
    required List<Speciality> specialities,
  }) : _specialities = specialities;

  DoctorProfile profile;

  /// Saved leave and date exceptions (R21).
  final List<Leave> leaves;

  /// The branch's list itself, so renamed or added specialities show.
  final List<Speciality> _specialities;

  /// The doctor as Schedule lists them: once, with every speciality.
  Doctor get doctor => Doctor(
    id: profile.id,
    name: profile.name,
    specialities: [
      for (final m in profile.memberships)
        ?_specialities.where((s) => s.id == m.specialityId).firstOrNull,
    ],
  );
}

final class _Branch {
  _Branch({
    required this.specialities,
    required this.doctors,
    required this.items,
    required this.closed,
    required this.takenOnSave,
  });

  _Branch.empty()
    : specialities = [],
      doctors = [],
      items = [],
      closed = [],
      takenOnSave = [];

  final List<Speciality> specialities;
  final List<_DoctorData> doctors;

  /// Every booking, all days, cancelled ones included.
  final List<Appointment> items;
  final List<({String doctorId, DateTime at})> closed;
  final List<Appointment> takenOnSave;

  _DoctorData doctor(String id) {
    for (final d in doctors) {
      if (d.profile.id == id) return d;
    }
    throw const ApiException(statusCode: 404, code: 'doctor_not_found');
  }
}
