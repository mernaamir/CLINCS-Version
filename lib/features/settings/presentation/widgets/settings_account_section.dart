import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/settings/domain/services/settings_check.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/widgets/change_email_sheet.dart';

String? _nameError(Map<String, String> gaps, String field) =>
    gaps.containsKey(field)
    ? (field == SettingsField.nameAr
          ? 'settings_error_name_ar'.tr()
          : 'settings_error_name_en'.tr())
    : null;

class SettingsAccountSection extends StatefulWidget {
  const SettingsAccountSection({required this.email, super.key});

  final String email;

  @override
  State<SettingsAccountSection> createState() => _SettingsAccountSectionState();
}

class _SettingsAccountSectionState extends State<SettingsAccountSection> {
  final nameAr = TextEditingController();
  final nameEn = TextEditingController();
  late final email = TextEditingController(text: widget.email);
  bool _filled = false;

  @override
  void initState() {
    super.initState();
    _fill(context.read<BranchCubit>().state);
  }

  @override
  void didUpdateWidget(covariant SettingsAccountSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.email != widget.email) email.text = widget.email;
  }

  void _fill(BranchState state) {
    final name = state.clinicName;
    if (_filled || name == null) return;
    nameAr.text = name.ar;
    nameEn.text = name.en;
    _filled = true;
  }

  @override
  void dispose() {
    for (final controller in [nameAr, nameEn, email]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveName() async {
    final cubit = context.read<SettingsCubit>();
    if (cubit.state.savingName) return;
    final failure = await cubit.renameClinic(
      nameAr.text,
      nameEn.text,
      rename: context.read<BranchCubit>().renameClinic,
    );
    if (!mounted ||
        failure is ValidationFailure && cubit.state.nameErrors.isNotEmpty) {
      return;
    }
    AppToast.show(
      context,
      message: failure?.localizedMessage ?? 'settings_name_saved'.tr(),
    );
  }

  Future<void> _changeEmail() async {
    final changed = await showChangeEmailSheet(context);
    if (mounted && changed == true) {
      AppToast.show(context, message: 'settings_email_changed'.tr());
    }
  }

  @override
  Widget build(BuildContext context) => BlocListener<BranchCubit, BranchState>(
    listener: (context, state) => _fill(state),
    child: BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) => FormSection(
        title: 'settings_account'.tr(),
        subtitle: 'settings_account_sub'.tr(),
        children: [
          AppTextField(
            label: 'settings_name_ar'.tr(),
            controller: nameAr,
            required: true,
            errorText: _nameError(state.nameErrors, SettingsField.nameAr),
            onChanged: (_) => context.read<SettingsCubit>().editClinicName(
              SettingsField.nameAr,
            ),
            textInputAction: TextInputAction.next,
          ),
          AppTextField(
            label: 'settings_name_en'.tr(),
            controller: nameEn,
            required: true,
            textDirection: TextDirection.ltr,
            errorText: _nameError(state.nameErrors, SettingsField.nameEn),
            onChanged: (_) => context.read<SettingsCubit>().editClinicName(
              SettingsField.nameEn,
            ),
          ),
          AppButton(
            label: 'settings_name_save'.tr(),
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.small,
            expand: false,
            onPressed: _saveName,
            disabledReason: state.savingName ? 'common_loading'.tr() : null,
            showDisabledReason: false,
          ),
          AppTextField(
            label: 'settings_email'.tr(),
            controller: email,
            readOnly: true,
            textDirection: TextDirection.ltr,
          ),
          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, state) => AppButton(
              label: 'settings_email_change'.tr(),
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.small,
              expand: false,
              onPressed: _changeEmail,
              disabledReason: state.changingPassword || state.changingEmail
                  ? 'common_loading'.tr()
                  : null,
              showDisabledReason: false,
            ),
          ),
        ],
      ),
    ),
  );
}
