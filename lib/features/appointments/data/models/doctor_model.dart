import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/branches/data/models/branch_model.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

abstract final class DoctorModel {
  static DoctorProfile fromApi(
    Map<String, Object?> row,
    List<Speciality> specialities,
  ) {
    final serviceIds = _ids(row['services']).toSet();
    final departmentIds = _ids(row['specialities']).toSet();
    return DoctorProfile(
      id: (row['id']! as int).toString(),
      name: BranchModel.bilingual(row['name']),
      gender: switch (row['gender']) {
        'male' => Gender.male,
        'female' => Gender.female,
        _ => null,
      },
      title: _name(row['title']),
      bio: _name(row['about']),
      photoUrl: row['photo'] as String?,
      instagram: row['instagram'] as String? ?? '',
      certificates: List.unmodifiable([
        for (final item in _items(row['certificates']))
          if (item case {'name': final Object? name})
            BranchModel.bilingual(name),
      ]),
      memberships: List.unmodifiable([
        for (final speciality in specialities)
          if (departmentIds.contains(speciality.id))
            Membership(
              specialityId: speciality.id,
              serviceIds: List.unmodifiable([
                for (final service in speciality.services)
                  if (serviceIds.contains(service.id)) service.id,
              ]),
            ),
      ]),
      week: _week(row['weekly']),
    );
  }

  static Map<String, Object?> toApi(DoctorProfile doctor) => {
    'name': bilingual(doctor.name),
    'title': bilingual(doctor.title),
    'about': bilingual(doctor.bio),
    'gender': doctor.gender?.name,
    'instagram': doctor.instagram,
    'specialities': [
      for (final membership in doctor.memberships)
        int.parse(membership.specialityId),
    ],
    'services': {
      for (final membership in doctor.memberships)
        ...membership.serviceIds.map(int.parse),
    }.toList(),
    'certificates': [
      for (final certificate in doctor.certificates)
        {'name': bilingual(certificate)},
    ],
  };

  static List<Map<String, Object?>> weeklyToApi(Week week) => [
    for (final day in week)
      {
        'enabled': day.working,
        'times': day.starts.map(_time).toList(),
        if (day.capacity.isNotEmpty)
          'capacity': {
            for (final start in day.starts) _time(start): ?day.capacity[start],
          },
      },
  ];

  static List<Leave> leavesFromApi(String doctorId, Object? exceptions) => [
    // ASSUMPTION(api): Q-24, leave rows use the write shape plus an id.
    for (final item in _items(exceptions))
      if (item case {
        'id': final int id,
        'kind': 'leave',
        'from': final String from,
        'to': final String to,
      })
        Leave(
          id: id.toString(),
          doctorId: doctorId,
          from: dateOnly(DateTime.parse(from)),
          to: dateOnly(DateTime.parse(to)),
        ),
  ];

  /// A times exception replaces the weekly plan for the whole date.
  static Map<DateTime, WeekDay> timeOverridesFromApi(Object? exceptions) {
    final overrides = <DateTime, WeekDay>{};
    for (final item in _items(exceptions)) {
      if (item
          case {
                'kind': 'times',
                'day': final String day,
                'times': final List<Object?> times,
              } &&
              final Map<String, Object?> row) {
        final date = DateTime.tryParse(day);
        if (date != null &&
            dateToApi(date) == day &&
            times.every(
              (time) => time is String && _startTime.hasMatch(time),
            )) {
          overrides[date] = _day(true, times, row['capacity']);
        }
      }
    }
    return Map.unmodifiable(overrides);
  }

  static final _startTime = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

  static String dateToApi(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${_two(date.month)}-${_two(date.day)}';

  static Map<String, String> bilingual(LocalizedName name) => {
    'ar': name.ar,
    'en': name.en,
  };

  static LocalizedName _name(Object? json) => json == null
      ? const LocalizedName(ar: '', en: '')
      : BranchModel.bilingual(json);

  static Iterable<String> _ids(Object? json) =>
      _items(json).whereType<int>().map((id) => id.toString());

  static List<Object?> _items(Object? json) =>
      json is List<Object?> ? json : const [];

  static Week _week(Object? json) {
    final days = _items(json);
    return List.unmodifiable([
      for (var index = 0; index < DateTime.daysPerWeek; index++)
        switch (index < days.length ? days[index] : null) {
          {'enabled': final bool enabled, 'times': final List<Object?> times} &&
              final Map<String, Object?> row =>
            _day(enabled, times, row['capacity']),
          _ => const WeekDay(),
        },
    ]);
  }

  static WeekDay _day(bool working, List<Object?> times, Object? rawCapacity) {
    final starts = _starts(times);
    final capacity = rawCapacity is Map<String, Object?>
        ? rawCapacity
        : const <String, Object?>{};
    return WeekDay(
      working: working,
      starts: starts,
      capacity: Map.unmodifiable({
        for (final start in starts)
          if (capacity[_time(start)] case final int value
              when value >= 1 && value <= 10)
            start: value,
      }),
    );
  }

  static List<int> _starts(List<Object?> times) => List.unmodifiable(
    times.whereType<String>().map(_minutes).toSet().toList()..sort(),
  );

  static int _minutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * Duration.minutesPerHour + int.parse(parts[1]);
  }

  static String _time(int minutes) =>
      '${_two(minutes ~/ Duration.minutesPerHour)}:${_two(minutes % Duration.minutesPerHour)}';

  static String _two(int value) => value.toString().padLeft(2, '0');
}
