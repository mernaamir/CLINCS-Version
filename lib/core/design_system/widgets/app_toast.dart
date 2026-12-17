import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';

/// The short confirmation after an action (plan §4, canvas Today and
/// Attendance): navy, radius 16, 4 seconds, above the tab bar when there is
/// one, with "Undo" when the action can be undone. It rises in 200 ms
/// (plan §9). With a screen reader on, a toast with Undo stays until used,
/// so nobody loses the chance.
abstract final class AppToast {
  static const visibleFor = Duration(seconds: 4);

  static void show(
    BuildContext context, {
    required String message,
    VoidCallback? onUndo,
  }) {
    final colors = context.colors;
    final texts = context.texts;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: visibleFor,
        // 4 s for everyone (plan), except screen-reader users: a toast with
        // Undo stays until used, or they could never reach it.
        persist: onUndo != null && MediaQuery.accessibleNavigationOf(context),
        margin: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          0,
          AppSpacing.s16,
          AppSpacing.s16,
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          AppSpacing.s12,
          AppSpacing.s8,
          AppSpacing.s12,
        ),
        backgroundColor: colors.navy,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        content: Text(
          message,
          style: texts.body.copyWith(color: context.scheme.onPrimary),
        ),
        action: onUndo == null
            ? null
            : SnackBarAction(
                label: 'common_undo'.tr(),
                textColor: colors.toastAction,
                onPressed: onUndo,
              ),
      ),
      snackBarAnimationStyle: AnimationStyle(
        duration: AppMotion.of(context, AppMotion.toast),
        reverseDuration: AppMotion.of(context, AppMotion.toast),
        curve: AppMotion.standard,
      ),
    );
  }
}
