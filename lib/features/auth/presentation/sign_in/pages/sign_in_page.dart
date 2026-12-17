import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/widgets/auth_layout.dart';

/// Sign in (canvas Main, LoginErrors, LoginFailed, SessionExpired; R59,
/// CM-ACC-01). The app's first screen while signed out.
class SignInPage extends StatefulWidget {
  const SignInPage({
    this.onForgotPassword,
    this.onRegister,
    this.onPending,
    super.key,
  });

  /// Opens password reset with what is typed in the email field.
  final ValueChanged<String>? onForgotPassword;
  final VoidCallback? onRegister;

  /// The account is registered but not approved yet (R60).
  final ValueChanged<ClinicAccount>? onPending;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  late final _email = TextEditingController(
    text: context.read<SessionCubit>().state.lastEmail,
  );
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() => context.read<SignInCubit>().submit(
    email: _email.text,
    password: _password.text,
  );

  void _onChange(BuildContext context, SignInState state) {
    final account = state.account;
    if (account != null) {
      if (account.isApproved) {
        context.read<SessionCubit>().signedIn(account);
      } else {
        widget.onPending?.call(account);
      }
    } else if (state.wrongCredentials) {
      // The email stays; the password is typed again (canvas LoginFailed).
      _password.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final expired = context.select<SessionCubit, bool>((s) => s.state.expired);
    return BlocConsumer<SignInCubit, SignInState>(
      listenWhen: (a, b) => a.account != b.account || a.failure != b.failure,
      listener: _onChange,
      builder: (context, state) {
        final cubit = context.read<SignInCubit>();
        final failure = state.failure;
        final onRegister = widget.onRegister;
        final onForgotPassword = widget.onForgotPassword;
        return AuthScaffold(
          title: 'auth_sign_in_title'.tr(),
          subtitle: 'auth_sign_in_subtitle'.tr(),
          footer: onRegister == null
              ? null
              : AuthFooter(
                  question: 'auth_no_account'.tr(),
                  linkLabel: 'auth_register_link'.tr(),
                  onTap: onRegister,
                ),
          children: [
            if (failure != null)
              AuthBanner(
                tone: AuthBannerTone.error,
                message: switch (failure) {
                  UnauthorizedFailure() => 'auth_error_credentials'.tr(),
                  ValidationFailure() => 'auth_error_validation'.tr(),
                  _ => failure.localizedMessage,
                },
              )
            else if (expired)
              AuthBanner(
                tone: AuthBannerTone.info,
                message: 'error_session_ended'.tr(),
              ),
            AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 18,
                children: [
                  AppTextField(
                    label: 'auth_email'.tr(),
                    controller: _email,
                    placeholder: 'auth_email_placeholder'.tr(),
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    textDirection: TextDirection.ltr,
                    autofillHints: const [AutofillHints.email],
                    errorText: state.emailMissing
                        ? 'auth_error_email_missing'.tr()
                        : null,
                    onChanged: (_) => cubit.emailEdited(),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        label: 'auth_password'.tr(),
                        controller: _password,
                        password: true,
                        textInputAction: TextInputAction.done,
                        textDirection: TextDirection.ltr,
                        autofillHints: const [AutofillHints.password],
                        errorText: state.passwordMissing
                            ? 'auth_error_password_missing'.tr()
                            : null,
                        onChanged: (_) => cubit.passwordEdited(),
                      ),
                      if (onForgotPassword != null)
                        AuthLink(
                          label: 'auth_forgot_link'.tr(),
                          onTap: () => onForgotPassword(_email.text),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            AppButton(
              label: 'auth_sign_in_button'.tr(),
              onPressed: _submit,
              disabledReason: state.status == LoadStatus.loading
                  ? 'common_loading'.tr()
                  : null,
              showDisabledReason: false,
            ),
          ],
        );
      },
    );
  }
}
