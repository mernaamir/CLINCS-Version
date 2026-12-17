import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';

/// Two or more equal options on a grey track (canvas AllAppointments,
/// AddTime): the selected one white with navy text and radius 10. Each
/// option is 38 high inside a 3 px track: 44 to tap.
///
/// The canvas track is `track` (#E6EBF0), not neutralSoft as the plan's
/// short spec says; the canvas wins on look.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    required this.options,
    required this.selected,
    required this.onChanged,
    required this.semanticLabel,
    this.counts = const {},
    super.key,
  });

  /// Value and visible label, in reading order.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final String semanticLabel;

  /// Unread counts beside a label (canvas Notifications: «مواعيد ٢»).
  /// Hidden at zero.
  final Map<T, int> counts;

  static const _inset = 3.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.all(_inset),
        decoration: BoxDecoration(
          color: colors.track,
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        child: Row(
          children: [
            for (final (value, label) in options)
              Expanded(
                child: _Segment(
                  label: label,
                  count: counts[value] ?? 0,
                  selected: value == selected,
                  onTap: () => onChanged(value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.toggleItem);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.badge),
        decoration: BoxDecoration(
          color: selected ? context.scheme.surface : Colors.transparent,
          borderRadius: radius,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: colors.ink.withValues(alpha: 0.08),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: selected ? null : onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTapTarget - 2 * SegmentedControl._inset,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s6,
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.s6,
                    children: [
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: context.texts.body.copyWith(
                          color: selected ? colors.navy : colors.muted,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      if (count > 0)
                        _Count(text: AppFormat.of(context).number(count)),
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

class _Count extends StatelessWidget {
  const _Count({required this.text});

  final String text;

  static const _size = 18.0;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: _size, minHeight: _size),
    padding: const EdgeInsets.symmetric(horizontal: 5),
    decoration: BoxDecoration(
      color: context.colors.danger,
      borderRadius: BorderRadius.circular(_size / 2),
    ),
    // Hug the number: inside a Wrap an aligned box would take the width.
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        text,
        style: context.texts.micro.copyWith(
          color: context.scheme.onPrimary,
          height: 1,
        ),
      ),
    ),
  );
}
