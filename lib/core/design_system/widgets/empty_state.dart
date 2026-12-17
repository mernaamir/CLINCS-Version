import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';

/// Nothing to show yet (plan §4, canvas TodayEmpty): an icon, a title, a
/// line that says why, and an optional next step. The canvas draws some
/// empty states without a button (EmergencyOff), so it is optional.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'A next step needs both a label and an action',
       );

  final IconData icon;
  final String title;

  /// Optional: some drawn empty states have a title only.
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s24,
        vertical: 32,
      ),
      decoration: BoxDecoration(
        color: context.scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s6,
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: 40, color: context.colors.iconSoft),
          ),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: texts.bodyLarge.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (message != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Text(
                message!,
                textAlign: TextAlign.center,
                style: texts.caption,
              ),
            ),
          if (actionLabel != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpacing.s10),
              child: AppButton(
                label: actionLabel!,
                onPressed: onAction!,
                variant: AppButtonVariant.neutral,
                size: AppButtonSize.medium,
                expand: false,
              ),
            ),
        ],
      ),
    );
  }
}
