import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_parts.dart';

/// What the clinic does inside one speciality (canvas Doctors).
abstract interface class SpecialityActions {
  void toggle(Speciality speciality);
  void addService(Speciality speciality);
  void deleteService(Speciality speciality, Service service);
  void addDoctor(Speciality speciality);
  void edit(DoctorProfile doctor);
  void unlink(Speciality speciality, DoctorProfile doctor);
  void delete(DoctorProfile doctor);
  void deleteSpeciality(Speciality speciality);
}

/// One speciality (canvas Doctors, R23, R25): its name and counts; open,
/// its services and its doctors with «تعديل», «شيل من التخصص» and «حذف».
class SpecialityCard extends StatelessWidget {
  const SpecialityCard({
    required this.speciality,
    required this.catalogue,
    required this.expanded,
    required this.actions,
    super.key,
  });

  final Speciality speciality;
  final Catalogue catalogue;
  final bool expanded;
  final SpecialityActions actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final format = AppFormat.of(context);
    final doctors = catalogue.doctorsIn(speciality.id);
    final services = speciality.services.length;
    final name = localName(context, speciality.name);
    final divider = BorderSide(color: colors.neutralSoft);
    return Material(
      color: context.scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            hint: 'doctors_expand'.tr(namedArgs: {'name': name}),
            child: InkWell(
              onTap: () => actions.toggle(speciality),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: AppSpacing.s14,
                  ),
                  child: Row(
                    spacing: AppSpacing.s10,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: texts.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'doctors_summary'.tr(
                                namedArgs: {
                                  'doctors': 'doctors_count'.plural(
                                    doctors.length,
                                    args: [format.number(doctors.length)],
                                  ),
                                  'services': 'doctors_services_count'.plural(
                                    services,
                                    args: [format.number(services)],
                                  ),
                                },
                              ),
                              style: texts.caption,
                            ),
                          ],
                        ),
                      ),
                      AnimatedRotation(
                        turns: expanded ? 0.5 : 0,
                        duration: AppMotion.of(context, AppMotion.sheetClose),
                        child: Icon(
                          AppIcons.expand,
                          size: 18,
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (expanded) ...[
            DecoratedBox(
              decoration: BoxDecoration(border: Border(top: divider)),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s8,
                  children: [
                    _Label('doctors_services'.tr()),
                    if (speciality.services.isEmpty)
                      Text('doctors_no_services'.tr(), style: texts.caption),
                    Wrap(
                      spacing: AppSpacing.s6,
                      runSpacing: AppSpacing.s6,
                      children: [
                        for (final v in speciality.services)
                          _ServiceTag(
                            label: localName(context, v.name),
                            onDelete: () =>
                                actions.deleteService(speciality, v),
                          ),
                        _AddChip(
                          label: 'doctors_add_service'.tr(),
                          onTap: () => actions.addService(speciality),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(border: Border(top: divider)),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 0),
                child: Row(
                  children: [
                    Expanded(child: _Label('doctors_doctors'.tr())),
                    TextButton(
                      onPressed: () => actions.addDoctor(speciality),
                      child: Text('doctors_add_here'.tr()),
                    ),
                  ],
                ),
              ),
            ),
            if (doctors.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
                child: Text('doctors_no_doctors'.tr(), style: texts.caption),
              ),
            for (var i = 0; i < doctors.length; i++)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: i == 0 ? null : Border(top: divider),
                ),
                child: _DoctorRow(
                  doctor: doctors[i],
                  speciality: speciality,
                  catalogue: catalogue,
                  actions: actions,
                ),
              ),
            DecoratedBox(
              decoration: BoxDecoration(border: Border(top: divider)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s2,
                ),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s8,
                  children: [
                    TextButton.icon(
                      onPressed: doctors.isEmpty
                          ? () => actions.deleteSpeciality(speciality)
                          : null,
                      icon: const Icon(AppIcons.delete, size: 16),
                      label: Text('doctors_delete_speciality'.tr()),
                      style: TextButton.styleFrom(
                        foregroundColor: colors.danger,
                        disabledForegroundColor: colors.disabled,
                        textStyle: texts.caption,
                      ),
                    ),
                    if (doctors.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s8,
                        ),
                        child: Text(
                          'doctors_delete_speciality_locked'.tr(),
                          style: texts.caption,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.texts.caption.copyWith(fontWeight: FontWeight.w600),
  );
}

class _ServiceTag extends StatelessWidget {
  const _ServiceTag({required this.label, required this.onDelete});

  final String label;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.s12),
      decoration: BoxDecoration(
        color: colors.page,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              style: context.texts.caption.copyWith(color: colors.ink),
            ),
          ),
          IconButton(
            tooltip: 'doctors_delete_service'.tr(namedArgs: {'name': label}),
            onPressed: onDelete,
            icon: Icon(AppIcons.close, size: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.primarySoft,
    borderRadius: BorderRadius.circular(AppRadius.control),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: context.texts.caption.copyWith(
                color: context.scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _DoctorRow extends StatelessWidget {
  const _DoctorRow({
    required this.doctor,
    required this.speciality,
    required this.catalogue,
    required this.actions,
  });

  final DoctorProfile doctor;
  final Speciality speciality;
  final Catalogue catalogue;
  final SpecialityActions actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final format = AppFormat.of(context);
    final others = [
      for (final m in doctor.memberships)
        if (m.specialityId != speciality.id)
          ?catalogue.speciality(m.specialityId),
    ];
    final title = localName(context, doctor.title);
    final meta = others.isEmpty
        ? title
        : 'doctors_meta'.tr(
            namedArgs: {
              'title': title,
              'also': 'doctors_also_in'.tr(
                namedArgs: {
                  'names': format.list([
                    for (final s in others)
                      'doctors_quoted'.tr(
                        namedArgs: {'name': localName(context, s.name)},
                      ),
                  ]),
                },
              ),
            },
          );
    final canUnlink = others.isNotEmpty;
    final action = texts.caption.copyWith(fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s6,
        children: [
          Row(
            spacing: AppSpacing.s12,
            children: [
              DoctorAvatar(
                doctor: Doctor(
                  id: doctor.id,
                  name: doctor.name,
                  specialities: const [],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctorLabel(context, doctor.name),
                      style: texts.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(meta, style: texts.caption),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 44),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => actions.edit(doctor),
                  style: TextButton.styleFrom(textStyle: action),
                  child: Text('doctors_edit'.tr()),
                ),
                Flexible(
                  child: TextButton(
                    onPressed: canUnlink
                        ? () => actions.unlink(speciality, doctor)
                        : null,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.ink,
                      disabledForegroundColor: colors.disabled,
                      textStyle: action,
                    ),
                    child: Text('doctors_unlink'.tr()),
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => actions.delete(doctor),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.danger,
                    textStyle: action,
                  ),
                  child: Text('doctors_delete'.tr()),
                ),
              ],
            ),
          ),
          if (!canUnlink)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 52, end: 8),
              child: Text('doctors_only_speciality'.tr(), style: texts.micro),
            ),
        ],
      ),
    );
  }
}
