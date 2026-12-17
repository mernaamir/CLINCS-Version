import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/settings/domain/services/settings_check.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/cubit/settings_cubit.dart';

class SettingsPasswordSection extends StatefulWidget {
  const SettingsPasswordSection({super.key});

  @override
  State<SettingsPasswordSection> createState() =>
      _SettingsPasswordSectionState();
}

class _SettingsPasswordSectionState extends State<SettingsPasswordSection> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final controller in [_current, _next, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _changePassword() async {
    final cubit = context.read<SettingsCubit>();
    if (cubit.state.changingPassword || cubit.state.changingEmail) return;
    final failure = await cubit.changePassword(
      current: _current.text,
      next: _next.text,
      confirm: _confirm.text,
    );
    if (!mounted) return;
    if (failure == null) {
      for (final c in [_current, _next, _confirm]) {
        c.clear();
      }
      AppToast.show(context, message: 'settings_password_changed'.tr());
    } else if (failure is! ValidationFailure || cubit.state.gaps.isEmpty) {
      AppToast.show(context, message: failure.localizedMessage);
    }
  }

  static String? _error(SettingsState state, String field) =>
      switch (state.gaps[field]) {
        null => null,
        SettingsGap.wrong => 'settings_error_password_wrong'.tr(),
        SettingsGap.mismatch => 'settings_error_password_mismatch'.tr(),
        SettingsGap.length => 'settings_error_password_length'.tr(),
        SettingsGap.invalid => 'settings_error_password_invalid'.tr(),
        _ => switch (field) {
          SettingsField.current => 'settings_error_current_missing'.tr(),
          SettingsField.next => 'settings_error_next_missing'.tr(),
          _ => 'settings_error_confirm_missing'.tr(),
        },
      };

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final cubit = context.read<SettingsCubit>();
          AppTextField field(
            String label,
            TextEditingController controller,
            String name,
          ) => AppTextField(
            label: label,
            controller: controller,
            password: true,
            readOnly: state.changingPassword,
            errorText: _error(state, name),
            onChanged: (_) => cubit.edited(name),
            textInputAction: TextInputAction.next,
          );
          return FormSection(
            title: 'settings_password'.tr(),
            children: [
              field(
                'settings_password_current'.tr(),
                _current,
                SettingsField.current,
              ),
              field('settings_password_new'.tr(), _next, SettingsField.next),
              field(
                'settings_password_confirm'.tr(),
                _confirm,
                SettingsField.confirm,
              ),
              AppButton(
                label: state.changingPassword
                    ? 'common_loading'.tr()
                    : 'settings_password_save'.tr(),
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.small,
                expand: false,
                disabledReason: state.changingPassword || state.changingEmail
                    ? 'common_loading'.tr()
                    : null,
                showDisabledReason: false,
                onPressed: _changePassword,
              ),
            ],
          );
        },
      );
}
