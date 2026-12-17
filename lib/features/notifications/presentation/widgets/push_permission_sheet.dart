import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';

/// After the first sign-in (canvas NotifPermission, STATUS D-015): why
/// alerts matter, then the device's own prompt. "Not now", or closing the
/// sheet, leaves them off; the notifications page then offers the device
/// settings.
Future<void> askForPushPermission(BuildContext context) async {
  final cubit = context.read<NotificationsCubit>();
  final allow = await showAppSheet<bool>(
    context: context,
    title: 'notif_permission_title'.tr(),
    lead: const PushPermissionBell(),
    builder: (_) => const PushPermissionBody(),
  );
  if (allow ?? false) {
    final result = await cubit.allow();
    if (result == PushPermission.granted && context.mounted) {
      AppToast.show(context, message: 'notif_permission_on'.tr());
    }
  } else {
    cubit.decline();
  }
}

/// The bell tile over the sheet title. Public for the gallery and goldens.
class PushPermissionBell extends StatelessWidget {
  const PushPermissionBell({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ExcludeSemantics(
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: context.colors.primarySoft,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Icon(
          AppIcons.notificationsOn,
          size: 26,
          color: context.scheme.primary,
        ),
      ),
    ),
  );
}

/// The inside of the permission sheet. Public for the gallery and goldens.
class PushPermissionBody extends StatelessWidget {
  const PushPermissionBody({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    final reasons = [
      'notif_permission_booking'.tr(),
      'notif_permission_cancel'.tr(),
      'notif_permission_emergency'.tr(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        Text('notif_permission_lead'.tr(), style: texts.body),
        for (final reason in reasons)
          Row(
            spacing: AppSpacing.s10,
            children: [
              Icon(AppIcons.done, size: 18, color: colors.success),
              Expanded(child: Text(reason, style: texts.body)),
            ],
          ),
        const SizedBox(height: AppSpacing.s6),
        AppButton(
          label: 'notif_permission_allow'.tr(),
          onPressed: () => Navigator.of(context).pop(true),
        ),
        AppButton(
          label: 'notif_permission_later'.tr(),
          variant: AppButtonVariant.tertiary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        Text(
          'notif_permission_footnote'.tr(),
          textAlign: TextAlign.center,
          style: texts.caption.copyWith(color: colors.muted),
        ),
      ],
    );
  }
}
