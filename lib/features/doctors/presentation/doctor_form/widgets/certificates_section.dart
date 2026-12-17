import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';

/// «الشهادات» (canvas DoctorForm, R26, CM-DOC-06/07): names only, each
/// with Arabic and English and a delete; one name alone blocks «حفظ».
class CertificatesSection extends StatelessWidget {
  const CertificatesSection({required this.state, super.key});

  final DoctorFormState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DoctorFormCubit>();
    return FormSection(
      title: 'doctor_form_certs'.tr(),
      subtitle: 'doctor_form_certs_sub'.tr(),
      children: [
        for (final (i, c) in state.certificates.indexed)
          c.open
              ? _Editor(
                  key: ValueKey(c.id),
                  certificate: c,
                  error: state.showCertificateError(i)
                      ? c.en.trim().isEmpty
                            ? 'doctor_form_cert_missing_en'.tr()
                            : 'doctor_form_cert_missing_ar'.tr()
                      : null,
                  onAr: (v) => cubit.setCertificate(i, ar: v),
                  onEn: (v) => cubit.setCertificate(i, en: v),
                  onConfirm: () => cubit.confirmCertificate(i),
                  onRemove: () => cubit.removeCertificate(i),
                )
              : _Saved(
                  key: ValueKey(c.id),
                  certificate: c,
                  onRemove: () => cubit.removeCertificate(i),
                ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            label: 'doctor_form_cert_new'.tr(),
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.small,
            expand: false,
            onPressed: cubit.addCertificate,
          ),
        ),
      ],
    );
  }
}

class _Saved extends StatelessWidget {
  const _Saved({required this.certificate, required this.onRemove, super.key});

  final CertificateDraft certificate;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
    decoration: BoxDecoration(
      color: context.colors.page,
      borderRadius: BorderRadius.circular(AppRadius.control),
    ),
    child: Row(
      spacing: AppSpacing.s10,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                certificate.ar,
                style: context.texts.body.copyWith(fontWeight: FontWeight.w500),
              ),
              Text(
                certificate.en,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.end,
                style: context.texts.caption,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'doctor_form_cert_delete'.tr(),
          onPressed: onRemove,
          icon: Icon(AppIcons.delete, size: 18, color: context.colors.danger),
        ),
      ],
    ),
  );
}

class _Editor extends StatefulWidget {
  const _Editor({
    required this.certificate,
    required this.error,
    required this.onAr,
    required this.onEn,
    required this.onConfirm,
    required this.onRemove,
    super.key,
  });

  final CertificateDraft certificate;
  final String? error;
  final ValueChanged<String> onAr;
  final ValueChanged<String> onEn;
  final VoidCallback onConfirm;
  final VoidCallback onRemove;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final _ar = TextEditingController(text: widget.certificate.ar);
  late final _en = TextEditingController(text: widget.certificate.en);

  @override
  void dispose() {
    _ar.dispose();
    _en.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.error;
    final missingEn = widget.certificate.en.trim().isEmpty;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: context.colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          AppTextField(
            label: 'doctor_form_cert_ar'.tr(),
            controller: _ar,
            required: true,
            errorText: error != null && !missingEn ? error : null,
            onChanged: widget.onAr,
          ),
          AppTextField(
            label: 'doctor_form_cert_en'.tr(),
            controller: _en,
            required: true,
            textDirection: TextDirection.ltr,
            errorText: error != null && missingEn ? error : null,
            onChanged: widget.onEn,
          ),
          Row(
            spacing: AppSpacing.s8,
            children: [
              AppButton(
                label: 'doctor_form_cert_add'.tr(),
                variant: AppButtonVariant.neutral,
                size: AppButtonSize.small,
                expand: false,
                onPressed: widget.onConfirm,
              ),
              AppButton(
                label: 'doctor_form_cert_remove'.tr(),
                variant: AppButtonVariant.destructive,
                size: AppButtonSize.small,
                expand: false,
                onPressed: widget.onRemove,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
