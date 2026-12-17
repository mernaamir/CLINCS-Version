import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// A service the clinic offers under one speciality (R25): a bilingual
/// name only, no price, duration or image (KB DOCTORS, legacy services).
final class Service extends Equatable {
  const Service({required this.id, required this.name});

  final String id;
  final LocalizedName name;

  @override
  List<Object?> get props => [id, name];
}

/// A speciality the clinic named itself, in both languages, with its
/// services (R25). Repeated names are allowed (CM-DOC-09).
final class Speciality extends Equatable {
  const Speciality({
    required this.id,
    required this.name,
    this.services = const [],
  });

  final String id;
  final LocalizedName name;
  final List<Service> services;

  Speciality copyWith({List<Service>? services}) =>
      Speciality(id: id, name: name, services: services ?? this.services);

  @override
  List<Object?> get props => [id, name, services];
}

/// A doctor's place in one speciality and the services they give there
/// (R23, R25: chosen per membership).
final class Membership extends Equatable {
  const Membership({required this.specialityId, this.serviceIds = const []});

  final String specialityId;
  final List<String> serviceIds;

  @override
  List<Object?> get props => [specialityId, serviceIds];
}

/// One weekday of a doctor's recurring starts (R21, R22): exact starts,
/// no duration. [starts] are minutes from midnight, ascending, each once.
final class WeekDay extends Equatable {
  const WeekDay({
    this.working = false,
    this.starts = const [],
    this.capacity = const {},
  });

  final bool working;
  final List<int> starts;
  final Map<int, int> capacity;

  int capacityAt(int start) => capacity[start] ?? 1;

  WeekDay copyWith({bool? working, List<int>? starts}) => WeekDay(
    working: working ?? this.working,
    starts: starts ?? this.starts,
    capacity: starts == null || capacity.isEmpty
        ? capacity
        : Map.unmodifiable({
            for (final start in starts)
              if (capacity.containsKey(start)) start: capacity[start]!,
          }),
  );

  @override
  List<Object?> get props => [working, starts, capacity];
}

/// Seven [WeekDay]s, Sunday first (R21: Sunday to Saturday).
typedef Week = List<WeekDay>;

/// Sunday = 0 … Saturday = 6, the [Week] index of [date].
int weekIndexOf(DateTime date) => date.weekday % DateTime.daysPerWeek;

/// An empty week: no working day.
const Week emptyWeek = [
  WeekDay(),
  WeekDay(),
  WeekDay(),
  WeekDay(),
  WeekDay(),
  WeekDay(),
  WeekDay(),
];

/// A doctor's profile as the clinic edits it (R24, CM-DOC-03). The
/// identity and the starts are shared by every membership (R23).
final class DoctorProfile extends Equatable {
  const DoctorProfile({
    required this.id,
    required this.name,
    required this.gender,
    required this.title,
    required this.bio,
    this.photoUrl,
    this.instagram = '',
    this.certificates = const [],
    this.memberships = const [],
    this.week = emptyWeek,
  });

  /// Empty for a doctor that is not saved yet.
  final String id;

  /// Without «د.»: the app adds it (CM-DOC-04).
  final LocalizedName name;
  final Gender? gender;
  final LocalizedName title;

  /// «عرّف بنفسك», written by hand in both languages.
  final LocalizedName bio;
  final String? photoUrl;

  /// The only contact link; empty hides it from patients (R42).
  final String instagram;

  /// Names only, no files (R26).
  final List<LocalizedName> certificates;
  final List<Membership> memberships;
  final Week week;

  bool isIn(String specialityId) =>
      memberships.any((m) => m.specialityId == specialityId);

  Membership? membershipIn(String specialityId) =>
      memberships.where((m) => m.specialityId == specialityId).firstOrNull;

  DoctorProfile copyWith({
    String? id,
    List<Membership>? memberships,
    Week? week,
    String? photoUrl,
  }) => DoctorProfile(
    id: id ?? this.id,
    name: name,
    gender: gender,
    title: title,
    bio: bio,
    photoUrl: photoUrl ?? this.photoUrl,
    instagram: instagram,
    certificates: certificates,
    memberships: memberships ?? this.memberships,
    week: week ?? this.week,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    gender,
    title,
    bio,
    photoUrl,
    instagram,
    certificates,
    memberships,
    week,
  ];
}

/// The branch's specialities and doctors (R23, R25).
final class Catalogue extends Equatable {
  const Catalogue({this.specialities = const [], this.doctors = const []});

  final List<Speciality> specialities;
  final List<DoctorProfile> doctors;

  List<DoctorProfile> doctorsIn(String specialityId) => [
    for (final d in doctors)
      if (d.isIn(specialityId)) d,
  ];

  Speciality? speciality(String id) =>
      specialities.where((s) => s.id == id).firstOrNull;

  DoctorProfile? doctor(String id) =>
      doctors.where((d) => d.id == id).firstOrNull;

  Catalogue copyWith({
    List<Speciality>? specialities,
    List<DoctorProfile>? doctors,
  }) => Catalogue(
    specialities: specialities ?? this.specialities,
    doctors: doctors ?? this.doctors,
  );

  @override
  List<Object?> get props => [specialities, doctors];
}

/// A date exception (R21): from one date to another, both included. It
/// wins over the weekly starts; one day when [from] equals [to].
final class Leave extends Equatable {
  const Leave({
    required this.id,
    required this.doctorId,
    required this.from,
    required this.to,
  });

  final String id;
  final String doctorId;
  final DateTime from;
  final DateTime to;

  bool get oneDay => from == to;

  /// Whether [at] falls on one of its dates.
  bool covers(DateTime at) {
    final day = DateTime(at.year, at.month, at.day);
    return !day.isBefore(from) && !day.isAfter(to);
  }

  @override
  List<Object?> get props => [id, doctorId, from, to];
}

/// The edits R21 allows on a [Week]. Each returns a new week; starts stay
/// ascending and each start once per day.
extension WeekEdits on Week {
  Week _with(int day, WeekDay value) => [
    for (var i = 0; i < length; i++) i == day ? value : this[i],
  ];

  Week setWorking(int day, {required bool working}) =>
      _with(day, this[day].copyWith(working: working));

  /// Adds [minute] to [day]; a start already there stays once.
  Week addStart(int day, int minute) => _with(
    day,
    this[day].copyWith(
      starts: ({...this[day].starts, minute}.toList()..sort()),
    ),
  );

  Week removeStart(int day, int minute) => _with(
    day,
    this[day].copyWith(
      starts: [
        for (final m in this[day].starts)
          if (m != minute) m,
      ],
    ),
  );

  Week replaceStart(int day, int from, int to) =>
      removeStart(day, from).addStart(day, to);

  /// «نسخ أوقات الأحد لكل الأيام»: every other working day takes Sunday's
  /// starts; days off stay off (R21, no confirmation).
  Week copySunday() => [
    first,
    for (final d in skip(1))
      d.working ? d.copyWith(starts: List.of(first.starts)) : d,
  ];

  /// The starts patients can book on [day]: none on a day off.
  List<int> activeStarts(int day) => this[day].working ? this[day].starts : [];
}
