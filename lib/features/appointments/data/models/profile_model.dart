import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/branches/data/models/branch_model.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// «ملف العيادة» as `clinic-v1.yaml` has it: a branch's `profile`,
/// `insuranceIds` and pictures in `/bootstrap`, and the body of
/// `PUT /branches/{id}/profile` (docs/api/profile.md).
abstract final class ProfileModel {
  static BranchProfile trimmed(BranchProfile profile) => profile.copyWith(
    name: _trim(profile.name),
    address: _trim(profile.address),
    phone: profile.phone.trim(),
    mapsUrl: profile.mapsUrl.trim(),
  );

  static LocalizedName _trim(LocalizedName name) =>
      LocalizedName(ar: name.ar.trim(), en: name.en.trim());

  /// One branch row of `/bootstrap`. Missing values read as empty, so one
  /// unfinished branch does not stop the others from loading.
  static BranchProfile fromApi(Map<String, Object?> branch) {
    final profile = _map(branch['profile']);
    return BranchProfile(
      name: _name(profile['name']),
      governorateId: _id(profile['governorateId']),
      areaId: _id(profile['areaId']),
      address: _name(profile['address']),
      phone: profile['phone'] as String? ?? '',
      mapsUrl: profile['mapsUrl'] as String? ?? '',
      // ASSUMPTION(api): Q-30, a link the server keeps has its place.
      mapsResolved: (profile['mapsUrl'] as String? ?? '').isNotEmpty,
      hours: hours(profile['hours']),
      insurerIds: {
        for (final id in _list(branch['insuranceIds']))
          if (id is int) id.toString(),
      },
      branchImage: switch (branch['photo']) {
        final String url when url.isNotEmpty => MediaImage(url, url: url),
        _ => null,
      },
      gallery: List.unmodifiable([
        for (final photo in _list(branch['insidePhotos']))
          if (photo case {'id': final int id, 'url': final String url})
            MediaImage(id.toString(), url: url),
      ]),
    );
  }

  /// The logo «ملف العيادة» shows: the branch's own, else the account's.
  static MediaImage? logo(Object? branchLogo, Object? accountLogo) =>
      switch ((branchLogo, accountLogo)) {
        (final String url, _) when url.isNotEmpty => MediaImage(url),
        (_, final String url) when url.isNotEmpty => MediaImage(url),
        _ => null,
      };

  /// `profile.departments` of a branch.
  static List<Speciality> specialities(
    Object? departments,
  ) => List.unmodifiable([
    for (final department in _list(departments))
      if (department case {'id': final int id, 'name': final Object? name})
        Speciality(
          id: id.toString(),
          name: BranchModel.bilingual(name),
          services: List.unmodifiable([
            for (final service in _list(_map(department)['services']))
              if (service case {'id': final int id, 'name': final Object? name})
                Service(id: id.toString(), name: BranchModel.bilingual(name)),
          ]),
        ),
  ]);

  // ASSUMPTION(api): Q-20, each governorate is {id, name, areas: [{id,
  // name}]} and each insurer {id, name}.
  static List<Governorate> governorates(Object? json) => List.unmodifiable([
    for (final row in _list(json))
      if (row case {'id': final int id, 'name': final Object? name})
        Governorate(
          id: id.toString(),
          name: BranchModel.bilingual(name),
          areas: List.unmodifiable([
            for (final area in _list(_map(row)['areas']))
              if (area case {'id': final int id, 'name': final Object? name})
                Area(id: id.toString(), name: BranchModel.bilingual(name)),
          ]),
        ),
  ]);

  static List<Insurer> insurers(Object? json) => List.unmodifiable([
    for (final row in _list(json))
      if (row case {'id': final int id, 'name': final Object? name})
        Insurer(id: id.toString(), name: BranchModel.bilingual(name)),
  ]);

  /// `profile` of `PUT /branches/{id}/profile`. The branch's specialities
  /// go with it unchanged, as the contract requires them.
  // ASSUMPTION(api): Q-18, the departments sent are kept as they are.
  static Map<String, Object?> toApi(
    BranchProfile profile,
    List<Speciality> specialities,
  ) => {
    'name': _bilingual(profile.name),
    'address': _bilingual(profile.address),
    'governorateId': int.parse(profile.governorateId!),
    'areaId': int.parse(profile.areaId!),
    'phone': profile.phone,
    'mapsUrl': profile.mapsUrl,
    'hours': [
      for (final day in profile.hours)
        [
          for (final period in day)
            {'from': _clock(period.from), 'to': _clock(period.to)},
        ],
    ],
    'departments': [
      for (final speciality in specialities)
        {
          'id': int.parse(speciality.id),
          'name': _bilingual(speciality.name),
          'services': [
            for (final service in speciality.services)
              {'id': int.parse(service.id), 'name': _bilingual(service.name)},
          ],
        },
    ],
  };

  /// Seven days from Sunday; a day without a period is closed.
  // ASSUMPTION(api): Q-19, the contract does not say where the week starts.
  static OpeningHours hours(Object? json) {
    final days = _list(json);
    return List.unmodifiable([
      for (var day = 0; day < DateTime.daysPerWeek; day++)
        List<Period>.unmodifiable([
          if (day < days.length)
            for (final period in _list(days[day]))
              if (period case {
                'from': final String from,
                'to': final String to,
              })
                Period(_minutes(from), _minutes(to)),
        ]),
    ]);
  }

  static int _minutes(String clock) {
    final [hours, minutes] = clock.split(':').map(int.parse).toList();
    return hours * 60 + minutes;
  }

  static String _clock(int minutes) =>
      '${_two(minutes ~/ 60)}:${_two(minutes % 60)}';

  static String _two(int value) => value.toString().padLeft(2, '0');

  static Map<String, String> _bilingual(LocalizedName name) => {
    'ar': name.ar,
    'en': name.en,
  };

  static LocalizedName _name(Object? json) => json == null
      ? const LocalizedName(ar: '', en: '')
      : BranchModel.bilingual(json);

  static String? _id(Object? json) => json is int ? json.toString() : null;

  static Map<String, Object?> _map(Object? value) =>
      value is Map<String, Object?> ? value : const {};

  static List<Object?> _list(Object? value) =>
      value is List<Object?> ? value : const [];
}
