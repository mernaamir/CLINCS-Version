import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_state.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/widgets/branch_data_section.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/widgets/opening_hours_editor.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/widgets/profile_media.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/widgets/profile_text.dart';

/// The text fields' controllers start from [initial]; a save or a reload
/// makes a new one.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    required this.initial,
    required this.top,
    required this.onOpenDoctors,
    super.key,
  });

  final BranchProfile initial;
  final Widget top;
  final VoidCallback onOpenDoctors;

  @override
  State<ProfileForm> createState() => ProfileFormState();
}

class ProfileFormState extends State<ProfileForm> {
  bool _pickingPhoto = false;

  static const _texts = [
    ProfileField.nameAr,
    ProfileField.nameEn,
    ProfileField.addressAr,
    ProfileField.addressEn,
    ProfileField.phone,
    ProfileField.mapsUrl,
  ];

  late final Map<String, TextEditingController> _controllers = {
    for (final f in _texts) f: TextEditingController(text: _initial(f)),
  };

  /// Where each field, and the pictures, sit: the missing list scrolls
  /// there.
  final _keys = {
    for (final f in [...ProfileField.form, ProfileField.logo])
      f: GlobalKey(debugLabel: f),
  };

  String _initial(String field) {
    final p = widget.initial;
    return switch (field) {
      ProfileField.nameAr => p.name.ar,
      ProfileField.nameEn => p.name.en,
      ProfileField.addressAr => p.address.ar,
      ProfileField.addressEn => p.address.en,
      ProfileField.phone => p.phone,
      ProfileField.mapsUrl => p.mapsUrl,
      _ => '',
    };
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _reveal(String field) {
    final target = _keys[field]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: AppMotion.of(context, AppMotion.page),
      alignment: 0.1,
    );
  }

  void _openMissing(String field) => switch (field) {
    ProfileField.specialities || ProfileField.doctors => widget.onOpenDoctors(),
    _ => _reveal(field),
  };

  Future<void> _save() async {
    if (_pickingPhoto) return;
    final cubit = context.read<ProfileCubit>();
    final failure = await cubit.save();
    if (!mounted) return;
    switch (failure) {
      case null:
        AppToast.show(context, message: 'profile_saved'.tr());
      case ValidationFailure():
        final first = cubit.state.gaps.keys.firstOrNull;
        if (first != null) _reveal(first);
      default:
        AppToast.show(context, message: failure.localizedMessage);
    }
  }

  Future<void> _pickPhoto(ProfilePhotoKind kind) async {
    final cubit = context.read<ProfileCubit>();
    if (_pickingPhoto || cubit.state.saving || cubit.state.mediaBusy) return;
    final branchId = cubit.state.branchId;
    setState(() => _pickingPhoto = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );
      if (file == null || !mounted || cubit.state.branchId != branchId) return;
      final bytes = await file.readAsBytes();
      if (!mounted || cubit.state.branchId != branchId) return;
      final result = await cubit.uploadPhoto(kind, (
        name: file.name,
        bytes: bytes,
        mimeType: file.mimeType,
      ));
      if (!mounted || cubit.state.branchId != branchId) return;
      AppToast.show(
        context,
        message: switch (result) {
          Ok(value: false) => 'profile_photo_preview_pending'.tr(),
          Ok() =>
            kind == ProfilePhotoKind.logo
                ? 'profile_logo_uploaded'.tr()
                : 'profile_photo_uploaded'.tr(),
          Err(failure: ValidationFailure(code: ProfileGap.logoDimensions)) =>
            'profile_logo_invalid_dimensions'.tr(),
          Err(failure: ValidationFailure()) =>
            'profile_logo_upload_invalid'.tr(),
          Err(:final failure) => failure.localizedMessage,
        },
      );
    } on Exception {
      if (mounted) {
        AppToast.show(context, message: 'profile_logo_pick_error'.tr());
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _refreshPhotos() async {
    final cubit = context.read<ProfileCubit>();
    final branchId = cubit.state.branchId;
    final result = await cubit.refreshPhotos();
    if (!mounted || cubit.state.branchId != branchId) return;
    AppToast.show(
      context,
      message: switch (result) {
        Ok(value: true) => 'profile_photo_uploaded'.tr(),
        Ok() => 'profile_photo_preview_pending'.tr(),
        Err(:final failure) => failure.localizedMessage,
      },
    );
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ProfileCubit, ProfileState>(
    builder: (context, state) {
      final cubit = context.read<ProfileCubit>();
      final data = state.data!;
      final form = state.form;
      final texts = context.texts;
      final colors = context.colors;
      return Column(
        children: [
          widget.top,
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 24),
              children: [
                if (state.missing.isNotEmpty) ...[
                  _MissingAlert(gaps: state.gaps, onOpen: _openMissing),
                  const SizedBox(height: AppSpacing.s14),
                ],
                Text(
                  'profile_intro'.tr(),
                  style: texts.body.copyWith(color: colors.inkSoft),
                ),
                const SizedBox(height: AppSpacing.s14),
                BranchDataSection(
                  state: state,
                  controllers: _controllers,
                  keys: _keys,
                ),
                const SizedBox(height: AppSpacing.cardGap),
                FormSection(
                  key: _keys[ProfileField.hours],
                  title: 'profile_hours'.tr(),
                  subtitle: 'profile_hours_sub'.tr(),
                  required: true,
                  spacing: AppSpacing.s2,
                  children: [
                    OpeningHoursEditor(hours: form.hours, cubit: cubit),
                    if (form.hours.every((d) => d.isEmpty) &&
                        state.gapFor(ProfileField.hours) != null)
                      FieldError('profile_error_hours'.tr()),
                  ],
                ),
                const SizedBox(height: AppSpacing.cardGap),
                InsuranceSection(
                  insurers: data.insurers,
                  selected: form.insurerIds,
                  cubit: cubit,
                ),
                const SizedBox(height: AppSpacing.cardGap),
                PhotosSection(
                  key: _keys[ProfileField.logo],
                  logo: data.logo,
                  branchImage: form.branchImage,
                  gallery: form.gallery,
                  cubit: cubit,
                  logoMissing: state.gapFor(ProfileField.logo) != null,
                  onPickPhoto: _pickPhoto,
                  onRefreshPhotos: _refreshPhotos,
                  mediaDisabled:
                      state.saving || state.mediaBusy || _pickingPhoto,
                  uploadingPhoto: state.uploadingPhoto,
                  previewPending: state.pendingPhotos.isNotEmpty,
                ),
              ],
            ),
          ),
          _Footer(state: state, pickingPhoto: _pickingPhoto, onSave: _save),
        ],
      );
    },
  );
}

/// «ما انشر الفرع. ناقص n خانات:» (canvas ProfileMissing, R48, R62):
/// each item opens its field.
class _MissingAlert extends StatelessWidget {
  const _MissingAlert({required this.gaps, required this.onOpen});

  final Map<String, List<String>> gaps;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final items = [
      for (final e in gaps.entries)
        if (profileMissingItem(e.key, e.value.first) case final label?)
          (e.key, label),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    final count = items.length;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.dangerSoft,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: BorderDirectional(
            start: BorderSide(color: colors.danger, width: 4),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s6,
            children: [
              Text(
                'profile_missing_title'.plural(
                  count,
                  args: [AppFormat.of(context).number(count)],
                ),
                style: texts.body.copyWith(
                  color: colors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final (field, label) in items)
                Semantics(
                  link: true,
                  child: InkWell(
                    onTap: () => onOpen(field),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s2,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.s6,
                        children: [
                          ExcludeSemantics(child: Text('•', style: texts.body)),
                          Expanded(
                            child: Text(
                              label,
                              style: texts.body.copyWith(
                                color: colors.ink,
                                decoration: TextDecoration.underline,
                                decorationColor: colors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              Text(
                'profile_missing_note'.tr(),
                style: texts.caption.copyWith(color: colors.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.state,
    required this.pickingPhoto,
    required this.onSave,
  });

  final ProfileState state;
  final bool pickingPhoto;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final blocked = state.showErrors && saveGaps(state.form).isNotEmpty;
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
              if (blocked)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    'profile_save_blocked'.tr(),
                    style: context.texts.caption.copyWith(
                      color: context.colors.danger,
                    ),
                  ),
                ),
              AppButton(
                label: 'profile_save'.tr(),
                disabledReason: state.saving || state.mediaBusy || pickingPhoto
                    ? 'profile_busy'.tr()
                    : null,
                showDisabledReason: false,
                onPressed: onSave,
              ),
              Text(
                'profile_save_note'.tr(),
                textAlign: TextAlign.center,
                style: context.texts.caption.copyWith(
                  color: context.colors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
