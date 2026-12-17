import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/acknowledgement_check.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';

/// Asks before an action with consequences (plan §4, canvas DeleteBranch,
/// FreezeConfirm, DeleteLastBranch). The title names the thing affected,
/// the consequences come as bullets, and two equal buttons follow: "Back"
/// on the start side, the action on the end side. Only those buttons
/// close it. Resolves to `true` when confirmed.
Future<bool> showConfirmSheet({
  required BuildContext context,
  required String title,
  required List<String> consequences,
  required String confirmLabel,
  bool destructive = true,
  String? warning,
  String? acknowledgement,
  String? acknowledgementHint,
}) async {
  final confirmed = await showAppSheet<bool>(
    context: context,
    title: title,
    dismissible: false,
    builder: (_) => ConfirmSheetContent(
      consequences: consequences,
      confirmLabel: confirmLabel,
      destructive: destructive,
      warning: warning,
      acknowledgement: acknowledgement,
      acknowledgementHint: acknowledgementHint,
    ),
  );
  return confirmed ?? false;
}

/// The content under the sheet title. Public for the component gallery.
class ConfirmSheetContent extends StatefulWidget {
  const ConfirmSheetContent({
    required this.consequences,
    required this.confirmLabel,
    this.destructive = true,
    this.warning,
    this.acknowledgement,
    this.acknowledgementHint,
    this.onResult,
    super.key,
  }) : assert(
         acknowledgement == null || acknowledgementHint != null,
         'Say why the button waits for the acknowledgement',
       );

  final List<String> consequences;
  final String confirmLabel;
  final bool destructive;

  /// Red notice above the list (canvas DeleteLastBranch).
  final String? warning;

  /// When set, the action waits for this box to be ticked.
  final String? acknowledgement;
  final String? acknowledgementHint;

  /// Defaults to popping the sheet with the result.
  final ValueChanged<bool>? onResult;

  @override
  State<ConfirmSheetContent> createState() => _ConfirmSheetContentState();
}

class _ConfirmSheetContentState extends State<ConfirmSheetContent> {
  bool _acknowledged = false;

  void _finish(bool value) => widget.onResult != null
      ? widget.onResult!(value)
      : Navigator.pop(context, value);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final waiting = widget.acknowledgement != null && !_acknowledged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        if (widget.warning != null)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s14,
              vertical: AppSpacing.s12,
            ),
            decoration: BoxDecoration(
              color: colors.dangerSoft,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s8,
              children: [
                Icon(AppIcons.alert, size: 18, color: colors.danger),
                Expanded(
                  child: Text(
                    widget.warning!,
                    style: texts.body.copyWith(color: colors.danger),
                  ),
                ),
              ],
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s6,
          children: [
            for (final line in widget.consequences)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s8,
                children: [
                  Text('•', style: texts.body.copyWith(color: colors.inkSoft)),
                  Expanded(
                    child: Text(
                      line,
                      style: texts.body.copyWith(color: colors.inkSoft),
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (widget.acknowledgement != null)
          AcknowledgementCheck(
            label: widget.acknowledgement!,
            checked: _acknowledged,
            destructive: widget.destructive,
            onChanged: (v) => setState(() => _acknowledged = v),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: AppButton(
                label: 'common_go_back'.tr(),
                variant: AppButtonVariant.neutral,
                onPressed: () => _finish(false),
              ),
            ),
            Expanded(
              child: AppButton(
                label: widget.confirmLabel,
                variant: widget.destructive
                    ? AppButtonVariant.destructiveFilled
                    : AppButtonVariant.primary,
                disabledReason: waiting ? widget.acknowledgementHint : null,
                showDisabledReason: false,
                onPressed: () => _finish(true),
              ),
            ),
          ],
        ),
        if (waiting)
          Text(
            widget.acknowledgementHint!,
            textAlign: TextAlign.center,
            style: texts.label.copyWith(
              color: colors.muted,
              fontWeight: FontWeight.w400,
            ),
          ),
      ],
    );
  }
}
