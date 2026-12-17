import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_parts.dart';

class DoctorPhotoSection extends StatelessWidget {
  const DoctorPhotoSection({
    super.key,
    required this.state,
    required this.pickingPhoto,
    required this.onPick,
  });

  final DoctorFormState state;
  final bool pickingPhoto;
  final VoidCallback onPick;

  Widget _avatar() {
    final fallback = FittedBox(
      child: DoctorAvatar(
        doctor: Doctor(
          id: state.id,
          name: LocalizedName(
            ar: state.field(DoctorField.nameAr),
            en: state.field(DoctorField.nameEn),
          ),
          specialities: const [],
        ),
      ),
    );
    final ImageProvider<Object>? image = switch ((
      state.selectedPhoto,
      state.photoUrl,
    )) {
      (final photo?, _) => MemoryImage(photo.bytes),
      (null, final url?) when url.isNotEmpty => NetworkImage(url),
      _ => null,
    };
    return SizedBox.square(
      dimension: 72,
      child: image == null
          ? fallback
          : ClipOval(
              child: Image(
                image: image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'doctor_form_photo'.tr(),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Row(
          spacing: AppSpacing.s14,
          children: [
            _avatar(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s6,
                children: [
                  AppButton(
                    label: state.uploadingPhoto
                        ? 'profile_photo_uploading'.tr()
                        : 'doctor_form_photo_upload'.tr(),
                    variant: AppButtonVariant.neutral,
                    size: AppButtonSize.small,
                    expand: false,
                    disabledReason: state.saving || pickingPhoto
                        ? 'common_loading'.tr()
                        : null,
                    showDisabledReason: false,
                    onPressed: onPick,
                  ),
                  Text(
                    'doctor_form_photo_hint'.tr(),
                    style: context.texts.micro,
                  ),
                  if (state.photoFailure case final failure?)
                    FieldError(
                      '${'doctor_form_photo_failed'.tr()} ${failure is ValidationFailure ? 'profile_logo_upload_invalid'.tr() : failure.localizedMessage}',
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DoctorIdentitySection extends StatelessWidget {
  const DoctorIdentitySection({
    super.key,
    required this.state,
    required this.fields,
  });

  final DoctorFormState state;
  final Map<DoctorField, TextEditingController> fields;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DoctorFormCubit>();
    Widget field(
      DoctorField f,
      String label, {
      String? hint,
      bool ltr = false,
    }) => AppTextField(
      label: label,
      controller: fields[f],
      required: true,
      hint: hint,
      textDirection: ltr ? TextDirection.ltr : null,
      errorText: state.showErrors && state.isMissing(f)
          ? 'doctor_form_required'.tr()
          : null,
      onChanged: (v) => cubit.setField(f, v),
      textInputAction: TextInputAction.next,
    );
    return FormSection(
      title: 'doctor_form_identity'.tr(),
      children: [
        field(
          DoctorField.nameAr,
          'doctor_form_name_ar'.tr(),
          hint: 'doctor_form_name_ar_hint'.tr(),
        ),
        field(
          DoctorField.nameEn,
          'doctor_form_name_en'.tr(),
          hint: 'doctor_form_name_en_hint'.tr(),
          ltr: true,
        ),
        field(DoctorField.titleAr, 'doctor_form_title_ar'.tr()),
        field(
          DoctorField.titleEn,
          'doctor_form_title_en'.tr(),
          hint: 'doctor_form_title_hint'.tr(),
          ltr: true,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s6,
          children: [
            FieldLabel(label: 'doctor_form_gender'.tr(), required: true),
            Semantics(
              container: true,
              label: 'doctor_form_gender'.tr(),
              child: Wrap(
                spacing: AppSpacing.s8,
                children: [
                  for (final g in Gender.values)
                    _GenderPill(
                      label: switch (g) {
                        Gender.male => 'gender_male'.tr(),
                        Gender.female => 'gender_female'.tr(),
                      },
                      selected: state.gender == g,
                      onTap: () => cubit.setGender(g),
                    ),
                ],
              ),
            ),
            if (state.showErrors && state.genderMissing)
              FieldError('doctor_form_gender_missing'.tr()),
          ],
        ),
      ],
    );
  }
}

class _GenderPill extends StatelessWidget {
  const _GenderPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.navy : context.scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? BorderSide.none
              : BorderSide(color: colors.controlLine),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSizes.minTapTarget,
              minWidth: 64,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: context.texts.body.copyWith(
                    color: selected ? context.scheme.onPrimary : colors.ink,
                    fontWeight: selected ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DoctorServicesSection extends StatelessWidget {
  const DoctorServicesSection({super.key, required this.state});

  final DoctorFormState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DoctorFormCubit>();
    final colors = context.colors;
    return FormSection(
      title: 'doctor_form_services'.tr(),
      subtitle: 'doctor_form_services_sub'.tr(),
      children: [
        for (final m in state.memberships)
          if (state.specialities
                  .where((s) => s.id == m.specialityId)
                  .firstOrNull
              case final speciality?)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.neutralSoft)),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.s10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s8,
                  children: [
                    Text(
                      'doctor_form_in'.tr(
                        namedArgs: {
                          'name': localName(context, speciality.name),
                        },
                      ),
                      style: context.texts.body.copyWith(
                        color: colors.navy,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (speciality.services.isEmpty)
                      Text(
                        'doctors_no_services'.tr(),
                        style: context.texts.caption,
                      )
                    else
                      Wrap(
                        spacing: AppSpacing.s6,
                        runSpacing: AppSpacing.s6,
                        children: [
                          for (final v in speciality.services)
                            ServiceChip(
                              label: localName(context, v.name),
                              selected: m.serviceIds.contains(v.id),
                              onTap: () =>
                                  cubit.toggleService(speciality.id, v.id),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class DoctorAboutSection extends StatelessWidget {
  const DoctorAboutSection({
    super.key,
    required this.state,
    required this.fields,
    required this.instagram,
  });

  final DoctorFormState state;
  final Map<DoctorField, TextEditingController> fields;
  final TextEditingController instagram;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DoctorFormCubit>();
    Widget bio(DoctorField f, String label, {bool ltr = false}) => AppTextField(
      label: label,
      controller: fields[f],
      required: true,
      maxLines: 4,
      textDirection: ltr ? TextDirection.ltr : null,
      errorText: state.showErrors && state.isMissing(f)
          ? 'doctor_form_required'.tr()
          : null,
      onChanged: (v) => cubit.setField(f, v),
    );
    return FormSection(
      title: 'doctor_form_bio'.tr(),
      children: [
        bio(DoctorField.bioAr, 'doctor_form_bio_ar'.tr()),
        bio(DoctorField.bioEn, 'doctor_form_bio_en'.tr(), ltr: true),
        Text('doctor_form_bio_note'.tr(), style: context.texts.micro),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.colors.neutralSoft)),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.s10),
            child: AppTextField(
              label: 'doctor_form_instagram'.tr(),
              controller: instagram,
              optional: true,
              placeholder: 'https://instagram.com/…',
              hint: 'doctor_form_instagram_hint'.tr(),
              keyboardType: TextInputType.url,
              textDirection: TextDirection.ltr,
              onChanged: cubit.setInstagram,
            ),
          ),
        ),
      ],
    );
  }
}

class DoctorFormFooter extends StatelessWidget {
  const DoctorFormFooter({
    super.key,
    required this.state,
    required this.pickingPhoto,
    required this.onSave,
  });

  final DoctorFormState state;
  final bool pickingPhoto;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final block = state.showErrors ? state.block : null;
    final message = switch (block) {
      null => null,
      MissingFields() => 'doctor_form_blocked_fields'.tr(),
      PartialCertificate(:final number, :final missingEn) =>
        missingEn
            ? 'doctor_form_blocked_cert_en'.tr(
                namedArgs: {'n': AppFormat.of(context).number(number)},
              )
            : 'doctor_form_blocked_cert_ar'.tr(
                namedArgs: {'n': AppFormat.of(context).number(number)},
              ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.scheme.surface,
        border: Border(top: BorderSide(color: context.colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s6,
            children: [
              if (message != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    style: context.texts.caption.copyWith(
                      color: context.colors.danger,
                    ),
                  ),
                ),
              AppButton(
                label: state.saving
                    ? 'common_loading'.tr()
                    : 'doctor_form_save'.tr(),
                onPressed: onSave,
                disabledReason: state.saving || pickingPhoto
                    ? 'common_loading'.tr()
                    : null,
                showDisabledReason: false,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
