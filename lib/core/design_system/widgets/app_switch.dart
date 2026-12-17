import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';

/// An on/off switch with a 44 tap area, its state spoken (canvas WeekTimes
/// and Emergency): 48x28 track, 22 knob; on sits at the end side.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    required this.value,
    required this.label,
    required this.onChanged,
    this.activeColor,
    super.key,
  });

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  /// The track when on: navy by default; danger for «طوارئ ٢٤/٧».
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final duration = AppMotion.of(context, AppMotion.toggle);
    return Semantics(
      container: true,
      toggled: value,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: SizedBox(
          width: 48,
          height: AppSizes.minTapTarget,
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              curve: AppMotion.standard,
              width: 48,
              height: 28,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                // The canvas off track (#C9D3DB) is under 3:1 on white;
                // `disabled` meets it (ADR 0008).
                color: value ? activeColor ?? colors.navy : colors.disabled,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: AnimatedAlign(
                duration: duration,
                curve: AppMotion.standard,
                alignment: value
                    ? AlignmentDirectional.centerEnd
                    : AlignmentDirectional.centerStart,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: context.scheme.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colors.ink.withValues(alpha: 0.2),
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
