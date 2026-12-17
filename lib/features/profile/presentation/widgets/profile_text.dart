import 'package:easy_localization/easy_localization.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';

/// The red line under [field] for [code] (canvas ProfileMissing); null
/// for a field the page marks another way.
String? profileFieldError(String field, String code) => switch (field) {
  ProfileField.nameAr => 'profile_error_name_ar'.tr(),
  ProfileField.nameEn => 'profile_error_name_en'.tr(),
  ProfileField.governorate => 'profile_error_governorate'.tr(),
  ProfileField.area => 'profile_error_area'.tr(),
  ProfileField.addressAr => 'profile_error_address_ar'.tr(),
  ProfileField.addressEn => 'profile_error_address_en'.tr(),
  ProfileField.phone when code == ProfileGap.length =>
    'profile_error_phone_length'.tr(),
  ProfileField.phone => 'profile_error_phone'.tr(),
  ProfileField.mapsUrl when code == ProfileGap.notGoogle =>
    'profile_error_maps_google'.tr(),
  ProfileField.mapsUrl when code == ProfileGap.unresolved =>
    'profile_error_maps_unresolved'.tr(),
  ProfileField.mapsUrl => 'profile_error_maps'.tr(),
  ProfileField.hours => 'profile_error_hours'.tr(),
  _ => null,
};

/// The item of the missing list for [field] (canvas ProfileMissing);
/// null for a code the app does not know.
String? profileMissingItem(String field, String code) => switch (field) {
  ProfileField.nameAr => 'profile_name_ar'.tr(),
  ProfileField.nameEn => 'profile_name_en'.tr(),
  ProfileField.governorate => 'profile_governorate'.tr(),
  ProfileField.area => 'profile_area'.tr(),
  ProfileField.addressAr => 'profile_address_ar'.tr(),
  ProfileField.addressEn => 'profile_address_en'.tr(),
  ProfileField.phone => 'profile_phone'.tr(),
  ProfileField.mapsUrl when code == ProfileGap.unresolved =>
    'profile_missing_maps'.tr(),
  ProfileField.mapsUrl => 'profile_maps'.tr(),
  ProfileField.hours => 'profile_hours'.tr(),
  ProfileField.logo => 'profile_missing_logo'.tr(),
  ProfileField.specialities => 'profile_missing_specialities'.tr(),
  ProfileField.doctors => 'profile_missing_doctors'.tr(),
  _ => null,
};
