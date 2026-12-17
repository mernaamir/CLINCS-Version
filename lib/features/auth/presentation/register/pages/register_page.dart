import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/cubit/register_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/widgets/auth_layout.dart';

/// Clinic registration: name, email, password (canvas Register; R36,
/// CM-ACC-04). The request goes to the admin; the clinic waits on
/// PendingApproval.
class RegisterPage extends StatefulWidget {
  const RegisterPage({
    required this.onBack,
    required this.onSignIn,
    required this.onSent,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onSignIn;
  final ValueChanged<ClinicAccount> onSent;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<RegisterCubit, RegisterState>(
        listenWhen: (a, b) => a.account != b.account,
        listener: (context, state) => widget.onSent(state.account!),
        builder: (context, state) {
          final cubit = context.read<RegisterCubit>();
          final failure = state.failure;
          return AuthScaffold(
            title: 'auth_register_title'.tr(),
            subtitle: 'auth_register_subtitle'.tr(),
            onBack: widget.onBack,
            footer: AuthFooter(
              question: 'auth_have_account'.tr(),
              linkLabel: 'auth_sign_in_link'.tr(),
              onTap: widget.onSignIn,
            ),
            children: [
              if (failure != null)
                AuthBanner(
                  tone: AuthBannerTone.error,
                  message: failure.localizedMessage,
                ),
              AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 18,
                  children: [
                    AppTextField(
                      label: 'auth_clinic_name'.tr(),
                      required: true,
                      controller: _name,
                      placeholder: 'auth_clinic_name_placeholder'.tr(),
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.organizationName],
                      errorText: state.nameMissing
                          ? 'auth_error_clinic_name_missing'.tr()
                          : null,
                      onChanged: (_) => cubit.nameEdited(),
                    ),
                    AppTextField(
                      label: 'auth_clinic_email'.tr(),
                      required: true,
                      controller: _email,
                      placeholder: 'auth_email_placeholder'.tr(),
                      hint: 'auth_clinic_email_hint'.tr(),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      textDirection: TextDirection.ltr,
                      autofillHints: const [AutofillHints.email],
                      errorText: switch (state.emailProblem) {
                        EmailProblem.missing => 'auth_error_email_missing'.tr(),
                        EmailProblem.invalid => 'auth_error_email_invalid'.tr(),
                        null => null,
                      },
                      onChanged: (_) => cubit.emailEdited(),
                    ),
                    AppTextField(
                      label: 'auth_password'.tr(),
                      required: true,
                      controller: _password,
                      password: true,
                      textInputAction: TextInputAction.done,
                      textDirection: TextDirection.ltr,
                      autofillHints: const [AutofillHints.newPassword],
                      errorText: state.passwordMissing
                          ? 'auth_error_password_missing'.tr()
                          : null,
                      onChanged: (_) => cubit.passwordEdited(),
                    ),
                  ],
                ),
              ),
              AppButton(
                label: 'auth_register_button'.tr(),
                disabledReason: state.status == LoadStatus.loading
                    ? 'common_loading'.tr()
                    : null,
                showDisabledReason: false,
                onPressed: () => cubit.submit(
                  clinicName: _name.text,
                  email: _email.text,
                  password: _password.text,
                ),
              ),
            ],
          );
        },
      );
}
