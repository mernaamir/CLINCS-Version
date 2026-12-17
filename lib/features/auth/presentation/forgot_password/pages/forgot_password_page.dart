import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/widgets/auth_layout.dart';

/// Password reset link (canvas ForgotPassword, before and after sending;
/// R59).
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    required this.onBack,
    this.initialEmail = '',
    super.key,
  });

  /// Back to sign-in, from the header and from the "sent" panel.
  final VoidCallback onBack;

  /// ASSUMPTION(design): what was typed on sign-in carries over; the
  /// canvas does not say (ADR 0010).
  final String initialEmail;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final _email = TextEditingController(text: widget.initialEmail.trim());

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ForgotPasswordCubit, ForgotPasswordState>(
        listenWhen: (a, b) => a.resent != b.resent,
        listener: (context, _) =>
            AppToast.show(context, message: 'auth_forgot_resent'.tr()),
        builder: (context, state) {
          final cubit = context.read<ForgotPasswordCubit>();
          final failure = state.failure;
          final loading = state.status == LoadStatus.loading
              ? 'common_loading'.tr()
              : null;
          return AuthScaffold(
            title: 'auth_forgot_title'.tr(),
            subtitle: 'auth_forgot_subtitle'.tr(),
            onBack: widget.onBack,
            children: [
              if (failure != null)
                AuthBanner(
                  tone: AuthBannerTone.error,
                  message: failure.localizedMessage,
                ),
              AppTextField(
                label: 'auth_email'.tr(),
                controller: _email,
                readOnly: state.sent || state.status == LoadStatus.loading,
                placeholder: 'auth_email_placeholder'.tr(),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.email],
                errorText: state.emailMissing
                    ? 'auth_error_email_missing'.tr()
                    : null,
                onChanged: (_) => cubit.emailEdited(),
              ),
              if (!state.sent)
                AppButton(
                  label: 'auth_forgot_send'.tr(),
                  disabledReason: loading,
                  showDisabledReason: false,
                  onPressed: () => cubit.send(_email.text),
                )
              else ...[
                const _SentPanel(),
                AppButton(
                  label: 'auth_back_to_sign_in'.tr(),
                  onPressed: widget.onBack,
                ),
                Center(
                  child: AuthLink(
                    label: 'auth_forgot_resend'.tr(),
                    disabledReason: loading,
                    onTap: () => cubit.send(_email.text),
                  ),
                ),
              ],
            ],
          );
        },
      );
}

/// Green confirmation that does not say whether the account exists.
class _SentPanel extends StatelessWidget {
  const _SentPanel();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s16),
        decoration: BoxDecoration(
          color: colors.successSoft,
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s12,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: colors.success,
                shape: BoxShape.circle,
              ),
              child: Icon(
                AppIcons.done,
                size: 18,
                color: context.scheme.onPrimary,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s2,
                children: [
                  // ASSUMPTION(design): canvas 14.5 snaps to bodyLarge.
                  Text(
                    'auth_forgot_sent_title'.tr(),
                    style: texts.bodyLarge.copyWith(
                      color: colors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'auth_forgot_sent_body'.tr(),
                    style: texts.caption.copyWith(color: colors.inkSoft),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
