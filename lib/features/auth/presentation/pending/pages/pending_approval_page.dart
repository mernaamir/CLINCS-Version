import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/text/bidi_isolate.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/widgets/auth_layout.dart';

/// The registration is with the admin (canvas PendingApproval; R60,
/// CM-ACC-05). Shown after registering and when a pending account signs
/// in. There is no rejection state.
class PendingApprovalPage extends StatelessWidget {
  const PendingApprovalPage({
    required this.account,
    required this.onBack,
    super.key,
  });

  final ClinicAccount account;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return AuthScaffold(
      title: 'auth_pending_title'.tr(),
      gap: 20,
      topPadding: 32,
      lead: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: colors.warningSoft,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Icon(AppIcons.time, size: 28, color: colors.warning),
        ),
      ),
      footer: AppButton(
        label: 'auth_back_to_sign_in'.tr(),
        variant: AppButtonVariant.neutral,
        onPressed: onBack,
      ),
      children: [
        // ASSUMPTION(design): canvas 14.5 snaps to bodyLarge.
        Text('auth_pending_body'.tr(), style: texts.bodyLarge),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s14,
          ),
          decoration: BoxDecoration(
            color: colors.page,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            spacing: AppSpacing.s10,
            children: [
              _Row(
                label: 'auth_pending_status'.tr(),
                value: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: StatusBadge(
                    label: 'auth_pending_badge'.tr(),
                    tone: StatusTone.warning,
                  ),
                ),
              ),
              _Row(
                label: 'auth_pending_clinic'.tr(),
                value: Text(account.clinicName, style: texts.body),
              ),
              _Row(
                label: 'auth_email'.tr(),
                value: Text(BidiIsolate.ltr(account.email), style: texts.body),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One label/value line with a 96-wide label column (canvas).
class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 96,
        child: Text(
          label,
          style: context.texts.body.copyWith(color: context.colors.muted),
        ),
      ),
      Expanded(child: value),
    ],
  );
}
