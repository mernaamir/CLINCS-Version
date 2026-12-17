import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';

/// One appointment inside a `GroupedCard` (plan §4 "appointment card",
/// canvas Today): time on the start side, then name, doctor line and an
/// optional third line, with the status badge at the end. Three lines at
/// most; actions go under it, aligned with the name.
///
/// Screen readers hear one sentence ([semanticLabel]) instead of the
/// pieces, so hidden labels still reach them.
class AppointmentRow extends StatelessWidget {
  const AppointmentRow({
    required this.time,
    required this.period,
    required this.name,
    required this.detail,
    required this.statusLabel,
    required this.statusTone,
    required this.semanticLabel,
    this.note,
    this.noteIsPhone = false,
    this.actions,
    this.onTap,
    super.key,
  });

  /// "5:30", formatted for the language.
  final String time;

  /// "مساءً" / "PM".
  final String period;
  final String name;

  /// Doctor and speciality ("د. طبيب، تقويم الأسنان").
  final String detail;

  /// Third line, e.g. phone booking (R68).
  final String? note;
  final bool noteIsPhone;

  final String statusLabel;
  final StatusTone statusTone;
  final String semanticLabel;

  /// Buttons under the row (attendance), aligned with the name.
  final Widget? actions;
  final VoidCallback? onTap;

  static const _timeWidth = 48.0;
  static const _gap = AppSpacing.s14;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          ExcludeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [
                SizedBox(
                  width: _timeWidth,
                  child: Column(
                    children: [
                      // Shrinks rather than clips at 130% text on 320 dp.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          time,
                          maxLines: 1,
                          style: texts.bodyLarge.copyWith(
                            color: colors.navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        period,
                        maxLines: 1,
                        style: texts.micro.copyWith(
                          color: colors.muted,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: texts.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: texts.caption,
                      ),
                      if (note != null)
                        Text(
                          note!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: texts.label.copyWith(
                            color: noteIsPhone ? colors.phone : colors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                StatusBadge(label: statusLabel, tone: statusTone),
              ],
            ),
          ),
          if (actions != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: _timeWidth + _gap,
              ),
              child: actions,
            ),
        ],
      ),
    );

    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: onTap == null ? row : InkWell(onTap: onTap, child: row),
    );
  }
}
