import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_select.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_state.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/widgets/profile_text.dart';

/// «بيانات العيادة»: the names, governorate and area, addresses, phone and
/// map link (canvas Profile, NewBranch). Edits go to the [ProfileCubit] in
/// the context, so «ملف العيادة» and «فرع جديد» share it.
class BranchDataSection extends StatelessWidget {
  const BranchDataSection({
    required this.state,
    required this.controllers,
    required this.keys,
    this.title,
    this.phoneLabel,
    this.areaHint,
    this.mapsHint,
    this.placeholders = const {},
    super.key,
  });

  /// «بيانات الفرع» on a new branch; «بيانات العيادة» otherwise.
  final String? title;
  final String? phoneLabel;
  final String? areaHint;
  final String? mapsHint;

  /// Field → the example the field shows while empty (canvas NewBranch).
  final Map<String, String> placeholders;

  final ProfileState state;
  final Map<String, TextEditingController> controllers;
  final Map<String, GlobalKey> keys;

  String? _error(String field) {
    final code = state.gapFor(field);
    return code == null ? null : profileFieldError(field, code);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    final form = state.form;
    final governorates = state.data!.governorates;
    final governorate = governorates
        .where((g) => g.id == form.governorateId)
        .firstOrNull;
    Widget text(
      String field,
      String label, {
      bool ltr = false,
      TextInputType? keyboard,
      String? prefix,
    }) => AppTextField(
      key: keys[field],
      label: label,
      controller: controllers[field],
      required: true,
      textDirection: ltr ? TextDirection.ltr : null,
      keyboardType: keyboard,
      prefixText: prefix,
      placeholder: placeholders[field],
      errorText: _error(field),
      onChanged: (v) => cubit.setText(field, v),
      textInputAction: TextInputAction.next,
    );
    Widget select(
      String field,
      String label, {
      required List<(String, String)> options,
      required String? value,
      required ValueChanged<String> onChanged,
      String? hint,
      bool enabled = true,
    }) {
      final error = _error(field);
      return Column(
        key: keys[field],
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s6,
        children: [
          FieldLabel(label: label, required: true),
          IgnorePointer(
            ignoring: !enabled,
            child: AppSelect<String>(
              placeholder: label,
              options: options,
              value: value,
              hasError: error != null,
              onChanged: onChanged,
            ),
          ),
          if (error != null)
            FieldError(error)
          else if (hint != null)
            Text(
              hint,
              style: context.texts.caption.copyWith(
                color: context.colors.inkSoft,
              ),
            ),
        ],
      );
    }

    final maps = form.mapsUrl.trim();
    return FormSection(
      title: title ?? 'profile_data'.tr(),
      children: [
        text(ProfileField.nameAr, 'profile_name_ar'.tr()),
        text(ProfileField.nameEn, 'profile_name_en'.tr(), ltr: true),
        select(
          ProfileField.governorate,
          'profile_governorate'.tr(),
          options: [
            for (final g in governorates) (g.id, localName(context, g.name)),
          ],
          value: form.governorateId,
          onChanged: cubit.setGovernorate,
        ),
        select(
          ProfileField.area,
          'profile_area'.tr(),
          options: [
            for (final a in governorate?.areas ?? const <Area>[])
              (a.id, localName(context, a.name)),
          ],
          value: form.areaId,
          onChanged: cubit.setArea,
          hint: areaHint ?? 'profile_area_hint'.tr(),
          enabled: governorate != null,
        ),
        text(ProfileField.addressAr, 'profile_address_ar'.tr()),
        text(ProfileField.addressEn, 'profile_address_en'.tr(), ltr: true),
        text(
          ProfileField.phone,
          phoneLabel ?? 'profile_phone'.tr(),
          ltr: true,
          keyboard: TextInputType.phone,
          prefix: '+965',
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s6,
          children: [
            text(
              ProfileField.mapsUrl,
              'profile_maps'.tr(),
              ltr: true,
              keyboard: TextInputType.url,
            ),
            if (form.mapsResolved &&
                maps.isNotEmpty &&
                _error(ProfileField.mapsUrl) == null)
              Text(
                'profile_maps_found'.tr(),
                style: context.texts.caption.copyWith(
                  color: context.colors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            Text(
              mapsHint ?? 'profile_maps_hint'.tr(),
              style: context.texts.caption.copyWith(
                color: context.colors.inkSoft,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
