part of 'fake_appointment_data_source.dart';

/// The profile side of [FakeAppointmentDataSource]: each branch's
/// «ملف العيادة», the account logo and the admin's lists, from
/// `assets/mock/profile.json`; and the server's check before publishing,
/// which also needs the branch's specialities (R48, R53).
///
/// ASSUMPTION(api): field names and codes are ours (docs/api/profile.md).
mixin _FakeProfile implements ProfileRemoteDataSource, PublishCheck {
  AssetBundle get _bundle;

  Duration get latency;

  Future<_Branch> _branch(String branchId);

  static const profileAsset = 'assets/mock/profile.json';

  _Profiles? _profiles;
  final _branchLogos = <String, MediaImage>{};
  int _nextGalleryImage = 0;

  Future<_Profiles> _loadProfiles() async =>
      _profiles ??= _Profiles.parse(await _bundle.loadString(profileAsset));

  @override
  Future<ProfileData> profile(String branchId, {bool refresh = false}) async {
    // The same wait as the rest of the store.
    await _branch(branchId);
    final store = await _loadProfiles();
    return ProfileData(
      profile: store.branches[branchId] ?? const BranchProfile(),
      logo: _branchLogos[branchId] ?? store.logo,
      branchLogo: _branchLogos[branchId],
      governorates: store.governorates,
      insurers: store.insurers,
    );
  }

  @override
  Future<ProfileData> blank() async {
    await Future<void>.delayed(latency);
    final store = await _loadProfiles();
    return ProfileData(
      profile: const BranchProfile(),
      logo: store.logo,
      governorates: store.governorates,
      insurers: store.insurers,
    );
  }

  @override
  Future<void> uploadPhoto(
    String branchId,
    ProfilePhotoKind kind,
    ImageUpload image,
  ) async {
    await _branch(branchId);
    if (kind == ProfilePhotoKind.logo) {
      _branchLogos[branchId] = MediaImage(image.name);
      return;
    }
    final store = await _loadProfiles();
    final profile = store.branches[branchId] ?? const BranchProfile();
    store.branches[branchId] = kind == ProfilePhotoKind.branch
        ? profile.copyWith(branchImage: MediaImage(image.name))
        : profile.copyWith(
            gallery: [
              ...profile.gallery,
              MediaImage('gallery-${_nextGalleryImage++}'),
            ],
          );
  }

  @override
  Future<BranchProfile> save(
    String branchId,
    BranchProfile profile, {
    bool requireHours = true,
    bool saveDetails = true,
    BranchProfile? originalMedia,
  }) async {
    await _branch(branchId);
    if (!saveDetails) {
      final store = await _loadProfiles();
      final saved = store.branches[branchId] ?? const BranchProfile();
      return store.branches[branchId] = saved.copyWith(
        insurerIds: profile.insurerIds,
      );
    }
    final gaps = saveGaps(profile, requireHours: requireHours);
    if (gaps.isNotEmpty) {
      throw ApiException(
        statusCode: 422,
        code: 'profile_invalid',
        fieldCodes: gaps,
      );
    }
    if (!_places(profile.mapsUrl.trim())) {
      throw const ApiException(
        statusCode: 422,
        code: 'profile_invalid',
        fieldCodes: {
          ProfileField.mapsUrl: [ProfileGap.unresolved],
        },
      );
    }
    String t(String s) => s.trim();
    final saved = profile.copyWith(
      name: LocalizedName(ar: t(profile.name.ar), en: t(profile.name.en)),
      address: LocalizedName(
        ar: t(profile.address.ar),
        en: t(profile.address.en),
      ),
      phone: t(profile.phone),
      mapsUrl: t(profile.mapsUrl),
      mapsResolved: true,
    );
    (await _loadProfiles()).branches[branchId] = saved;
    return saved;
  }

  @override
  Future<Map<String, List<String>>> gaps(
    String branchId, {
    bool requireHours = true,
  }) async {
    final branch = await _branch(branchId);
    final store = await _loadProfiles();
    return publishGaps(
      store.branches[branchId] ?? const BranchProfile(),
      hasLogo: (_branchLogos[branchId] ?? store.logo) != null,
      hasSpeciality: branch.specialities.isNotEmpty,
      requireHours: requireHours,
    );
  }

  /// Whether the link points at a place: a search with words, a short
  /// link with its code, or a /maps path beyond the bare page.
  static bool _places(String url) {
    final uri = Uri.parse(url);
    return switch (uri.host.toLowerCase()) {
      'maps.google.com' => (uri.queryParameters['q'] ?? '').trim().isNotEmpty,
      'maps.app.goo.gl' => uri.pathSegments.any((s) => s.isNotEmpty),
      _ => uri.pathSegments.where((s) => s.isNotEmpty).length > 1,
    };
  }
}

final class _Profiles {
  _Profiles({
    required this.logo,
    required this.governorates,
    required this.insurers,
    required this.branches,
  });

  factory _Profiles.parse(String source) {
    final json = jsonDecode(source) as Map<String, Object?>;
    LocalizedName name(Object? raw) {
      final m = raw! as Map<String, Object?>;
      return LocalizedName(ar: m['ar']! as String, en: m['en']! as String);
    }

    int minutes(Object? time) {
      final parts = (time! as String).split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    BranchProfile profile(Map<String, Object?> b) {
      final hours = b['hours']! as Map<String, Object?>;
      final image = b['branch_image'] as String?;
      return BranchProfile(
        name: name(b['name']),
        governorateId: b['governorate'] as String?,
        areaId: b['area'] as String?,
        address: name(b['address']),
        phone: b['phone']! as String,
        mapsUrl: b['maps_url']! as String,
        mapsResolved: b['maps_resolved']! as bool,
        hours: [
          for (final day in FakeAppointmentDataSource._weekdays)
            [
              for (final p in (hours[day] as List<Object?>?) ?? const [])
                if (p case [final Object from, final Object to])
                  Period(minutes(from), minutes(to)),
            ],
        ],
        insurerIds: {
          for (final id in b['insurers']! as List<Object?>) id! as String,
        },
        branchImage: image == null ? null : MediaImage(image),
        gallery: [
          for (final id in b['gallery']! as List<Object?>)
            MediaImage(id! as String),
        ],
      );
    }

    Map<String, Object?> map(Object? raw) => raw! as Map<String, Object?>;
    List<Object?> list(Object? raw) => raw! as List<Object?>;

    final logo = json['logo'] as String?;
    return _Profiles(
      logo: logo == null ? null : MediaImage(logo),
      governorates: [
        for (final g in list(json['governorates']).map(map))
          Governorate(
            id: g['id']! as String,
            name: name(g['name']),
            areas: [
              for (final a in list(g['areas']).map(map))
                Area(id: a['id']! as String, name: name(a['name'])),
            ],
          ),
      ],
      insurers: [
        for (final i in list(json['insurers']).map(map))
          Insurer(id: i['id']! as String, name: name(i['name'])),
      ],
      branches: {
        for (final e in map(json['branches']).entries)
          e.key: profile(map(e.value)),
      },
    );
  }

  final MediaImage? logo;
  final List<Governorate> governorates;
  final List<Insurer> insurers;
  final Map<String, BranchProfile> branches;
}
