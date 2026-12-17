import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

/// An area of a governorate, from the admin's bilingual list (R4).
final class Area extends Equatable {
  const Area({required this.id, required this.name});

  final String id;
  final LocalizedName name;

  @override
  List<Object?> get props => [id, name];
}

final class Governorate extends Equatable {
  const Governorate({
    required this.id,
    required this.name,
    this.areas = const [],
  });

  final String id;
  final LocalizedName name;
  final List<Area> areas;

  @override
  List<Object?> get props => [id, name, areas];
}

/// An insurance company from the admin's catalogue (R77).
final class Insurer extends Equatable {
  const Insurer({required this.id, required this.name});

  final String id;
  final LocalizedName name;

  @override
  List<Object?> get props => [id, name];
}

/// One opening period, minutes from midnight; [to] after [from] (R51).
final class Period extends Equatable {
  const Period(this.from, this.to);

  final int from;
  final int to;

  bool overlaps(Period other) => from < other.to && other.from < to;

  @override
  List<Object?> get props => [from, to];
}

/// Seven days of opening periods, Sunday first; a day with none is closed
/// (R51). Not the doctors' bookable starts.
typedef OpeningHours = List<List<Period>>;

const OpeningHours closedWeek = [[], [], [], [], [], [], []];

/// An uploaded picture. ASSUMPTION(api): the server gives an id and a URL;
/// the mock has no files, so a tile stands in (STATUS D-051).
final class MediaImage extends Equatable {
  const MediaImage(this.id, {this.url});

  final String id;
  final String? url;

  @override
  List<Object?> get props => [id, url];
}

enum ProfilePhotoKind { logo, branch, gallery }

/// What the clinic edits on «ملف العيادة» for one branch (R27, R47, R51,
/// R77). The logo lives beside it, in [ProfileData].
final class BranchProfile extends Equatable {
  const BranchProfile({
    this.name = const LocalizedName(ar: '', en: ''),
    this.governorateId,
    this.areaId,
    this.address = const LocalizedName(ar: '', en: ''),
    this.phone = '',
    this.mapsUrl = '',
    this.mapsResolved = false,
    this.hours = closedWeek,
    this.insurerIds = const {},
    this.branchImage,
    this.gallery = const [],
  });

  final LocalizedName name;
  final String? governorateId;
  final String? areaId;
  final LocalizedName address;

  /// Eight digits, Latin.
  final String phone;
  final String mapsUrl;

  /// The server found the place behind [mapsUrl] (R47).
  final bool mapsResolved;
  final OpeningHours hours;
  final Set<String> insurerIds;

  /// Optional: next to the clinic's name in the list of clinics.
  final MediaImage? branchImage;

  /// Optional, in the order patients swipe them.
  final List<MediaImage> gallery;

  /// Fields sent to the branch profile endpoint. Insurance and media are
  /// saved separately, and the map's resolved flag comes from the server.
  BranchProfile get details => copyWith(
    mapsResolved: false,
    insurerIds: const {},
    clearBranchImage: true,
    gallery: const [],
  );

  BranchProfile copyWith({
    LocalizedName? name,
    String? governorateId,
    String? areaId,
    bool clearArea = false,
    LocalizedName? address,
    String? phone,
    String? mapsUrl,
    bool? mapsResolved,
    OpeningHours? hours,
    Set<String>? insurerIds,
    MediaImage? branchImage,
    bool clearBranchImage = false,
    List<MediaImage>? gallery,
  }) => BranchProfile(
    name: name ?? this.name,
    governorateId: governorateId ?? this.governorateId,
    areaId: clearArea ? null : areaId ?? this.areaId,
    address: address ?? this.address,
    phone: phone ?? this.phone,
    mapsUrl: mapsUrl ?? this.mapsUrl,
    mapsResolved: mapsResolved ?? this.mapsResolved,
    hours: hours ?? this.hours,
    insurerIds: insurerIds ?? this.insurerIds,
    branchImage: clearBranchImage ? null : branchImage ?? this.branchImage,
    gallery: gallery ?? this.gallery,
  );

  @override
  List<Object?> get props => [
    name,
    governorateId,
    areaId,
    address,
    phone,
    mapsUrl,
    mapsResolved,
    hours,
    insurerIds,
    branchImage,
    gallery,
  ];
}

/// Everything «ملف العيادة» shows for a branch.
final class ProfileData extends Equatable {
  const ProfileData({
    required this.profile,
    this.logo,
    this.branchLogo,
    this.governorates = const [],
    this.insurers = const [],
  });

  final BranchProfile profile;

  /// The branch's logo, else the account's (R27).
  final MediaImage? logo;
  final MediaImage? branchLogo;
  final List<Governorate> governorates;
  final List<Insurer> insurers;

  ProfileData copyWith({BranchProfile? profile, MediaImage? branchLogo}) =>
      ProfileData(
        profile: profile ?? this.profile,
        logo: branchLogo ?? logo,
        branchLogo: branchLogo ?? this.branchLogo,
        governorates: governorates,
        insurers: insurers,
      );

  @override
  List<Object?> get props => [
    profile,
    logo,
    branchLogo,
    governorates,
    insurers,
  ];
}
