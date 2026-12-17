import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_switch.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';

/// One day in [WeekTimes].
@immutable
class WeekTimesDay {
  const WeekTimesDay({
    required this.name,
    required this.times,
    required this.working,
  });

  /// The day name, already in the interface language.
  final String name;

  /// Start times, already formatted ("٤:٠٠ مساءً").
  final List<String> times;

  /// Whether the doctor works this day.
  final bool working;
}

/// A doctor's booking times across the week (canvas WeekTimes, used by
/// DoctorForm and Times): a switch per day and the day's times as chips.
/// Tapping a time edits it; the × deletes it.
class WeekTimes extends StatelessWidget {
  const WeekTimes({
    required this.days,
    required this.onWorkingChanged,
    required this.onTimeTap,
    required this.onTimeDelete,
    required this.onAdd,
    super.key,
  });

  final List<WeekTimesDay> days;
  final void Function(int day, bool working) onWorkingChanged;
  final void Function(int day, int time) onTimeTap;
  final void Function(int day, int time) onTimeDelete;
  final ValueChanged<int> onAdd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < days.length; i++)
        _DayBlock(
          day: days[i],
          first: i == 0,
          onWorkingChanged: (v) => onWorkingChanged(i, v),
          onTimeTap: (t) => onTimeTap(i, t),
          onTimeDelete: (t) => onTimeDelete(i, t),
          onAdd: () => onAdd(i),
        ),
    ],
  );
}

class _DayBlock extends StatelessWidget {
  const _DayBlock({
    required this.day,
    required this.first,
    required this.onWorkingChanged,
    required this.onTimeTap,
    required this.onTimeDelete,
    required this.onAdd,
  });

  final WeekTimesDay day;
  final bool first;
  final ValueChanged<bool> onWorkingChanged;
  final ValueChanged<int> onTimeTap;
  final ValueChanged<int> onTimeDelete;
  final VoidCallback onAdd;

  String _summary(BuildContext context) {
    if (!day.working) return 'week_times_off'.tr();
    final n = day.times.length;
    if (n == 0) return 'week_times_none'.tr();
    return 'week_times_count'.plural(
      n,
      args: [AppFormat.of(context).number(n)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: first
            ? null
            : Border(top: BorderSide(color: colors.neutralSoft)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s6,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTapTarget,
              ),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  Expanded(
                    child: Text(
                      day.name,
                      style: texts.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // ASSUMPTION(design): canvas 12.5 snaps to caption (13).
                  Flexible(
                    child: Text(
                      _summary(context),
                      style: texts.caption,
                      textAlign: TextAlign.end,
                    ),
                  ),
                  AppSwitch(
                    value: day.working,
                    label: 'week_times_works'.tr(namedArgs: {'day': day.name}),
                    onChanged: onWorkingChanged,
                  ),
                ],
              ),
            ),
            if (day.working)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 4),
                child: Wrap(
                  spacing: AppSpacing.s6,
                  runSpacing: AppSpacing.s6,
                  children: [
                    for (var t = 0; t < day.times.length; t++)
                      _TimeChip(
                        time: day.times[t],
                        onTap: () => onTimeTap(t),
                        onDelete: () => onTimeDelete(t),
                      ),
                    _AddTime(onTap: onAdd),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Chip height: the canvas draws 36; raised to the 44 tap target (plan
/// §11, ADR 0008).
const _chipHeight = AppSizes.minTapTarget;

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    required this.time,
    required this.onTap,
    required this.onDelete,
  });

  final String time;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    return Material(
      color: colors.page,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _chipHeight),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _chipHeight),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.s12,
                    end: 4,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      time,
                      // ASSUMPTION(design): canvas 13.5 snaps to caption.
                      style: context.texts.caption.copyWith(color: colors.ink),
                    ),
                  ),
                ),
              ),
            ),
            Semantics(
              container: true,
              button: true,
              label: 'week_times_delete'.tr(),
              child: InkWell(
                onTap: onDelete,
                child: SizedBox(
                  width: 30,
                  height: _chipHeight,
                  child: Icon(AppIcons.close, size: 12, color: colors.muted),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTime extends StatelessWidget {
  const _AddTime({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.primarySoft,
      borderRadius: BorderRadius.circular(AppRadius.control),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _chipHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
            child: Center(
              widthFactor: 1,
              child: Text(
                'week_times_add'.tr(),
                style: context.texts.caption.copyWith(
                  color: context.scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
