import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/confirm_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/delete_doctor/cubit/delete_doctor_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/delete_doctor/widgets/delete_doctor_sheet.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/pages/doctor_form_args.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/widgets/doctor_sheets.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/widgets/speciality_card.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';

/// «التخصصات والأطباء» (canvas Doctors, R23, R25): the branch's
/// specialities, each opening onto its services and doctors.
class DoctorsPage extends StatelessWidget {
  const DoctorsPage({
    required this.subtitle,
    required this.openForm,
    required this.deleteCubit,
    this.onDoctorAdded,
    super.key,
  });

  /// "[clinic] – [branch]".
  final String subtitle;

  /// Opens «ملف الطبيب»; resolves to the saved doctor.
  final Future<DoctorProfile?> Function(DoctorFormArgs args) openForm;

  final VoidCallback? onDoctorAdded;

  /// A fresh cubit for each «حذف».
  final DeleteDoctorCubit Function() deleteCubit;

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(title: 'more_doctors_title'.tr(), subtitle: subtitle),
    body: BlocBuilder<DoctorsCubit, DoctorsState>(
      builder: (context, state) => switch (state.status) {
        LoadStatus.loading => const Padding(
          padding: EdgeInsets.all(AppSpacing.screenGutter),
          child: SkeletonList(),
        ),
        LoadStatus.failure => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenGutter),
          children: [
            EmptyState(
              icon: AppIcons.alert,
              title: state.failure.messageOrUnknown,
              actionLabel: 'common_retry'.tr(),
              onAction: () => context.read<DoctorsCubit>().retry(),
            ),
          ],
        ),
        LoadStatus.ready => _Ready(
          state: state,
          actions: _Actions(context, this, state),
        ),
      },
    ),
  );
}

class _Ready extends StatelessWidget {
  const _Ready({required this.state, required this.actions});

  final DoctorsState state;
  final _Actions actions;

  @override
  Widget build(BuildContext context) {
    final catalogue = state.catalogue;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 24),
      children: [
        Text(
          'doctors_intro'.tr(),
          style: context.texts.body.copyWith(color: context.colors.inkSoft),
        ),
        const SizedBox(height: AppSpacing.s14),
        Row(
          spacing: AppSpacing.s8,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppButton(
                label: 'doctors_add_doctor'.tr(),
                size: AppButtonSize.medium,
                disabledReason: state.isEmpty
                    ? 'doctors_pick_speciality'.tr()
                    : null,
                showDisabledReason: false,
                onPressed: actions.addDoctorAnywhere,
              ),
            ),
            Expanded(
              child: AppButton(
                label: 'doctors_add_speciality'.tr(),
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: actions.addSpeciality,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s14),
        if (state.isEmpty)
          EmptyState(
            icon: AppIcons.doctors,
            title: 'doctors_empty_title'.tr(),
            message: 'doctors_empty_text'.tr(),
          )
        else
          Column(
            spacing: AppSpacing.s14,
            children: [
              for (final s in catalogue.specialities)
                SpecialityCard(
                  key: ValueKey(s.id),
                  speciality: s,
                  catalogue: catalogue,
                  expanded: state.expanded.contains(s.id),
                  actions: actions,
                ),
            ],
          ),
      ],
    );
  }
}

/// The page's answers to each action: a sheet first when it needs input,
/// the cubit call, then a toast.
final class _Actions implements SpecialityActions {
  _Actions(this.context, this.page, this.state);

  final BuildContext context;
  final DoctorsPage page;
  final DoctorsState state;

  DoctorsCubit get _cubit => context.read<DoctorsCubit>();
  Catalogue get _catalogue => state.catalogue;
  String get _branchId => state.branchId!;

  void _toast(Failure? failure, String done) {
    if (!context.mounted) return;
    AppToast.show(context, message: failure?.localizedMessage ?? done);
  }

  String _name(Speciality s) => localName(context, s.name);

  Future<void> addSpeciality() async {
    final name = await showNameSheet(
      context,
      title: 'doctors_speciality_sheet_title'.tr(),
    );
    if (name == null) return;
    final failure = await _cubit.addSpeciality(name);
    if (!context.mounted) return;
    _toast(
      failure,
      'doctors_toast_speciality_added'.tr(
        namedArgs: {'name': localName(context, name)},
      ),
    );
  }

  Future<void> addDoctorAnywhere() async {
    final id = await showPickSpecialitySheet(
      context,
      specialities: _catalogue.specialities,
    );
    final speciality = id == null ? null : _catalogue.speciality(id);
    if (speciality == null || !context.mounted) return;
    await addDoctor(speciality);
  }

  @override
  void toggle(Speciality speciality) => _cubit.toggle(speciality.id);

  @override
  Future<void> addService(Speciality speciality) async {
    final name = await showNameSheet(
      context,
      title: 'doctors_service_sheet_title'.tr(
        namedArgs: {'name': _name(speciality)},
      ),
    );
    if (name == null) return;
    final failure = await _cubit.addService(speciality.id, name);
    if (!context.mounted) return;
    _toast(
      failure,
      'doctors_toast_service_added'.tr(
        namedArgs: {'name': localName(context, name)},
      ),
    );
  }

  @override
  Future<void> deleteService(Speciality speciality, Service service) async {
    final done = 'doctors_toast_service_deleted'.tr(
      namedArgs: {'name': localName(context, service.name)},
    );
    _toast(await _cubit.deleteService(speciality.id, service.id), done);
  }

  @override
  Future<void> addDoctor(Speciality speciality) async {
    final choice = await showLinkSheet(
      context,
      catalogue: _catalogue,
      speciality: speciality,
    );
    if (!context.mounted) return;
    switch (choice) {
      case null:
        return;
      case NewDoctorChoice():
        await _openForm(
          DoctorFormArgs.create(
            branchId: _branchId,
            catalogue: _catalogue,
            specialityId: speciality.id,
          ),
        );
      case ExistingDoctorChoice(:final doctorId, :final membership):
        final doctor = _catalogue.doctor(doctorId);
        if (doctor == null) return;
        final done = 'doctors_toast_linked'.tr(
          namedArgs: {
            'doctor': localName(context, doctor.name),
            'speciality': _name(speciality),
          },
        );
        _toast(await _cubit.link(doctorId, membership), done);
    }
  }

  @override
  Future<void> edit(DoctorProfile doctor) => _openForm(
    DoctorFormArgs.edit(
      branchId: _branchId,
      catalogue: _catalogue,
      doctor: doctor,
    ),
  );

  Future<void> _openForm(DoctorFormArgs args) async {
    final saved = await page.openForm(args);
    if (saved == null || !context.mounted) return;
    await _cubit.changed(draft: true);
    if (!context.mounted) return;
    _toast(
      null,
      'doctors_toast_saved'.tr(
        namedArgs: {'doctor': localName(context, saved.name)},
      ),
    );
    if (args.doctor == null) page.onDoctorAdded?.call();
  }

  @override
  Future<void> unlink(Speciality speciality, DoctorProfile doctor) async {
    final done = 'doctors_toast_unlinked'.tr(
      namedArgs: {
        'doctor': localName(context, doctor.name),
        'speciality': _name(speciality),
      },
    );
    _toast(await _cubit.unlink(doctor.id, speciality.id), done);
  }

  @override
  Future<void> delete(DoctorProfile doctor) async {
    final done = 'doctors_toast_deleted'.tr(
      namedArgs: {'doctor': localName(context, doctor.name)},
    );
    final cubit = page.deleteCubit();
    final load = cubit.load(_branchId, doctor.id);
    final deleted = await showDeleteDoctorSheet(
      context,
      cubit: cubit,
      doctor: doctor,
    );
    await load;
    final cancelled = cubit.state.cancelled;
    await cubit.close();
    if (deleted || cancelled > 0) await _cubit.changed(draft: false);
    if (deleted) _toast(null, done);
  }

  @override
  Future<void> deleteSpeciality(Speciality speciality) async {
    final confirmed = await showConfirmSheet(
      context: context,
      title: 'doctors_delete_speciality_title'.tr(
        namedArgs: {'name': _name(speciality)},
      ),
      consequences: ['doctors_delete_speciality_effect'.tr()],
      confirmLabel: 'doctors_delete_speciality'.tr(),
    );
    if (!confirmed || !context.mounted) return;
    final done = 'doctors_toast_speciality_deleted'.tr(
      namedArgs: {'name': _name(speciality)},
    );
    _toast(await _cubit.deleteSpeciality(speciality.id), done);
  }
}
