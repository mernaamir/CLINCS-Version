import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/widgets/certificates_section.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/widgets/doctor_form_sections.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/week_editor.dart';

/// «ملف الطبيب» (canvas DoctorForm, R24, R26, R42, CM-DOC-03…08): photo,
/// details, services per speciality, about, Instagram, certificates and
/// the weekly starts, all saved together by «حفظ». Pops with the saved
/// doctor.
class DoctorFormPage extends StatefulWidget {
  const DoctorFormPage({this.savedName, super.key});

  /// The doctor's name as saved; null for a new doctor.
  final LocalizedName? savedName;

  @override
  State<DoctorFormPage> createState() => _DoctorFormPageState();
}

class _DoctorFormPageState extends State<DoctorFormPage> {
  late final Map<DoctorField, TextEditingController> _fields;
  late final TextEditingController _instagram;
  bool _pickingPhoto = false;

  @override
  void initState() {
    super.initState();
    final state = context.read<DoctorFormCubit>().state;
    _fields = {
      for (final f in DoctorField.values)
        f: TextEditingController(text: state.field(f)),
    };
    _instagram = TextEditingController(text: state.instagram);
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    _instagram.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_pickingPhoto) return;
    final cubit = context.read<DoctorFormCubit>();
    final saved = await cubit.save();
    if (!mounted) return;
    if (saved != null) {
      if (cubit.state.photoPreviewPending) {
        AppToast.show(context, message: 'profile_photo_preview_pending'.tr());
      }
      Navigator.of(context).pop(saved);
      return;
    }
    final failure = cubit.state.failure;
    if (failure != null) {
      AppToast.show(context, message: failure.localizedMessage);
    }
  }

  Future<void> _pickPhoto() async {
    final cubit = context.read<DoctorFormCubit>();
    if (_pickingPhoto || cubit.state.saving) return;
    setState(() => _pickingPhoto = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      cubit.selectPhoto((
        name: file.name,
        bytes: bytes,
        mimeType: file.mimeType,
      ));
    } on Exception {
      if (mounted) {
        AppToast.show(context, message: 'profile_logo_pick_error'.tr());
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.savedName;
    return HeaderLayout(
      header: NestedHeader(
        title: name == null
            ? 'doctor_form_new_title'.tr()
            : 'doctor_form_edit_title'.tr(
                namedArgs: {'name': localName(context, name)},
              ),
        subtitle: 'more_doctors_title'.tr(),
      ),
      body: BlocBuilder<DoctorFormCubit, DoctorFormState>(
        builder: (context, state) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 24),
                children: [
                  DoctorPhotoSection(
                    state: state,
                    pickingPhoto: _pickingPhoto,
                    onPick: _pickPhoto,
                  ),
                  const SizedBox(height: AppSpacing.s14),
                  DoctorIdentitySection(state: state, fields: _fields),
                  const SizedBox(height: AppSpacing.s14),
                  DoctorServicesSection(state: state),
                  const SizedBox(height: AppSpacing.s14),
                  DoctorAboutSection(
                    state: state,
                    fields: _fields,
                    instagram: _instagram,
                  ),
                  const SizedBox(height: AppSpacing.s14),
                  CertificatesSection(state: state),
                  const SizedBox(height: AppSpacing.s14),
                  FormSection(
                    title: 'doctor_form_times'.tr(),
                    subtitle: 'doctor_form_times_sub'.tr(),
                    spacing: AppSpacing.s8,
                    children: [
                      WeekEditor(
                        week: state.week,
                        edits: context.read<DoctorFormCubit>(),
                        doctorName: name == null
                            ? null
                            : localName(context, name),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            DoctorFormFooter(
              state: state,
              pickingPhoto: _pickingPhoto,
              onSave: _save,
            ),
          ],
        ),
      ),
    );
  }
}
