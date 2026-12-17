import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';

/// A full-sentence checkbox that must be ticked before the action works
/// (plan §4, canvas DeleteLastBranch). The whole row toggles.
///
/// The empty box ring uses `disabled` (#8A96A1) rather than the canvas
/// #A3AEB8, which is under the 3:1 a control boundary needs on white.
class AcknowledgementCheck extends StatelessWidget {
  const AcknowledgementCheck({
    required this.label,
    required this.checked,
    required this.onChanged,
    this.destructive = true,
    super.key,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool> onChanged;

  /// Red when ticked (deleting); blue otherwise.
  final bool destructive;

  static const _box = 22.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = destructive ? colors.danger : context.scheme.primary;
    return Semantics(
      checked: checked,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onChanged(!checked),
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          child: Row(
            spacing: AppSpacing.s10,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: _box,
                height: _box,
                decoration: BoxDecoration(
                  color: checked ? fill : context.scheme.surface,
                  borderRadius: BorderRadius.circular(6),
                  border: checked
                      ? null
                      : Border.all(color: colors.disabled, width: 2),
                ),
                child: checked
                    ? Icon(
                        AppIcons.done,
                        size: 16,
                        color: context.scheme.onPrimary,
                      )
                    : null,
              ),
              Expanded(child: Text(label, style: context.texts.bodyLarge)),
            ],
          ),
        ),
      ),
    );
  }
}
