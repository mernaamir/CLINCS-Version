import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/settings/domain/services/settings_check.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/cubit/settings_cubit.dart';

Future<bool?> showChangeEmailSheet(BuildContext context) {
  final cubit = context.read<SettingsCubit>();
  cubit.resetEmailForm();
  return showAppSheet<bool>(
    context: context,
    title: 'settings_email_change'.tr(),
    subtitle: 'settings_email_change_hint'.tr(),
    dismissible: false,
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const _ChangeEmailForm()),
  );
}

class _ChangeEmailForm extends StatefulWidget {
  const _ChangeEmailForm();

  @override
  State<_ChangeEmailForm> createState() => _ChangeEmailFormState();
}

class _ChangeEmailFormState extends State<_ChangeEmailForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  Failure? _failure;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final cubit = context.read<SettingsCubit>();
    if (cubit.state.changingEmail) return;
    setState(() => _failure = null);
    final result = await cubit.changeEmail(
      email: _email.text,
      current: _password.text,
    );
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.pop(context, true);
      case Err(:final failure):
        if (failure is! ValidationFailure || cubit.state.emailGaps.isEmpty) {
          setState(() => _failure = failure);
        }
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, state) {
          final cubit = context.read<SettingsCubit>();
          final busy = state.changingEmail;
          final disabled = busy ? 'common_loading'.tr() : null;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s12,
            children: [
              AppTextField(
                label: 'settings_email_new'.tr(),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.next,
                required: true,
                readOnly: busy,
                onChanged: (_) => cubit.editEmailField(SettingsField.email),
                errorText: switch (state.emailGaps[SettingsField.email]) {
                  SettingsGap.required => 'auth_error_email_missing'.tr(),
                  SettingsGap.invalid => 'auth_error_email_invalid'.tr(),
                  SettingsGap.taken => 'error_email_taken'.tr(),
                  _ => null,
                },
              ),
              AppTextField(
                label: 'settings_password_current'.tr(),
                controller: _password,
                password: true,
                required: true,
                readOnly: busy,
                onChanged: (_) => cubit.editEmailField(SettingsField.current),
                errorText: switch (state.emailGaps[SettingsField.current]) {
                  SettingsGap.required => 'settings_error_current_missing'.tr(),
                  SettingsGap.wrong => 'settings_error_password_wrong'.tr(),
                  SettingsGap.invalid => 'settings_error_password_invalid'.tr(),
                  _ => null,
                },
              ),
              if (_failure case final failure?)
                FieldError(failure.localizedMessage),
              Row(
                spacing: AppSpacing.s10,
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'common_back'.tr(),
                      variant: AppButtonVariant.neutral,
                      disabledReason: disabled,
                      showDisabledReason: false,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Expanded(
                    child: AppButton(
                      label: disabled ?? 'settings_email_save'.tr(),
                      disabledReason: disabled,
                      showDisabledReason: false,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
}
