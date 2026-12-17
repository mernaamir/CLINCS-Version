import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';

/// The fields of «ملف العيادة», as the server names them in a 422.
abstract final class ProfileField {
  static const nameAr = 'nameAr';
  static const nameEn = 'nameEn';
  static const governorate = 'governorate';
  static const area = 'area';
  static const addressAr = 'addressAr';
  static const addressEn = 'addressEn';
  static const phone = 'phone';
  static const mapsUrl = 'mapsUrl';
  static const hours = 'hours';

  /// Publish only: the account logo and at least one speciality (R48,
  /// R53); a doctor with a missing field (admin edits).
  static const logo = 'logo';
  static const specialities = 'specialities';
  static const doctors = 'doctors';

  /// The form's fields, top to bottom.
  static const form = [
    nameAr,
    nameEn,
    governorate,
    area,
    addressAr,
    addressEn,
    phone,
    mapsUrl,
    hours,
  ];
}

/// Why a field fails.
abstract final class ProfileGap {
  static const required = 'required';
  static const length = 'length';
  static const notGoogle = 'not_google';
  static const unresolved = 'unresolved';
  static const logoDimensions = 'logo_invalid_dimensions';
}

/// Why a day's periods fail (R51).
enum PeriodProblem { order, overlap }

/// The first problem among one day's [periods]: a period that does not
/// end after it starts, then two that overlap.
PeriodProblem? periodProblem(List<Period> periods) {
  if (periods.any((p) => p.to <= p.from)) return PeriodProblem.order;
  for (var i = 0; i < periods.length; i++) {
    for (var j = i + 1; j < periods.length; j++) {
      if (periods[i].overlaps(periods[j])) return PeriodProblem.overlap;
    }
  }
  return null;
}

/// ASSUMPTION(api): the links the server accepts are Google Maps ones
/// (R47; docs/api/profile.md).
bool isGoogleMapsUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme || !uri.scheme.startsWith('http')) {
    return false;
  }
  final host = uri.host.toLowerCase();
  return host == 'maps.google.com' ||
      host == 'maps.app.goo.gl' ||
      host == 'goo.gl' && uri.path.startsWith('/maps') ||
      (host == 'google.com' || host == 'www.google.com') &&
          uri.path.startsWith('/maps');
}

/// What keeps [profile] from saving (R53: whitespace is empty): field →
/// codes, in the form's order. Empty when it saves.
///
/// A new branch's first save leaves the hours to «ملف العيادة» (canvas
/// NewBranch): with [requireHours] false they are not asked for. Publishing
/// still asks (R53).
Map<String, List<String>> saveGaps(
  BranchProfile profile, {
  bool requireHours = true,
}) {
  final gaps = <String, List<String>>{};
  void need(String field, String value) {
    if (value.trim().isEmpty) gaps[field] = [ProfileGap.required];
  }

  need(ProfileField.nameAr, profile.name.ar);
  need(ProfileField.nameEn, profile.name.en);
  if (profile.governorateId == null) {
    gaps[ProfileField.governorate] = [ProfileGap.required];
  }
  if (profile.areaId == null) gaps[ProfileField.area] = [ProfileGap.required];
  need(ProfileField.addressAr, profile.address.ar);
  need(ProfileField.addressEn, profile.address.en);
  final phone = profile.phone.trim();
  if (phone.isEmpty) {
    gaps[ProfileField.phone] = [ProfileGap.required];
  } else if (!RegExp(r'^\d{8}$').hasMatch(phone)) {
    gaps[ProfileField.phone] = [ProfileGap.length];
  }
  final maps = profile.mapsUrl.trim();
  if (maps.isEmpty) {
    gaps[ProfileField.mapsUrl] = [ProfileGap.required];
  } else if (!isGoogleMapsUrl(maps)) {
    gaps[ProfileField.mapsUrl] = [ProfileGap.notGoogle];
  }
  if (requireHours && profile.hours.every((d) => d.isEmpty) ||
      profile.hours.any((d) => periodProblem(d) != null)) {
    gaps[ProfileField.hours] = [ProfileGap.required];
  }
  return gaps;
}

/// What keeps the branch from publishing (R48, R53): the form, a map link
/// the server could not place, the account logo and a speciality.
Map<String, List<String>> publishGaps(
  BranchProfile profile, {
  required bool hasLogo,
  required bool hasSpeciality,
  bool requireHours = true,
}) {
  final gaps = saveGaps(profile, requireHours: requireHours);
  if (!gaps.containsKey(ProfileField.mapsUrl) && !profile.mapsResolved) {
    gaps[ProfileField.mapsUrl] = [ProfileGap.unresolved];
  }
  if (!hasLogo) gaps[ProfileField.logo] = [ProfileGap.required];
  if (!hasSpeciality) gaps[ProfileField.specialities] = [ProfileGap.required];
  return gaps;
}
