import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_parts.dart';

class ScheduleDaySection extends StatelessWidget {
  const ScheduleDaySection({
    super.key,
    required this.day,
    required this.today,
    required this.onTap,
  });

  final DoctorDay day;
  final DateTime today;
  final ValueChanged<Slot> onTap;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final colors = context.colors;
    final texts = context.texts;
    final date = format.date(day.date, withWeekday: true);
    final title = isSameDay(day.date, today)
        ? 'sched_day_today'.tr(namedArgs: {'date': date})
        : date;
    final working = day.kind == DayKind.working;
    final free = day.freeCount;
    final times = day.slots.map((slot) => slot.at).toSet().length;
    final summary = !working
        ? null
        : !day.availabilityKnown
        ? 'sched_availability_unknown'.tr()
        : free == 0
        ? 'sched_all_booked'.tr()
        : 'sched_day_summary'.tr(
            namedArgs: {
              'times': 'sched_times'.plural(
                times,
                args: [format.number(times)],
              ),
              'free': format.number(free),
            },
          );
    return Semantics(
      container: true,
      label: 'sched_day_label'.tr(namedArgs: {'date': date}),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s14),
        decoration: BoxDecoration(
          color: context.scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: AppSpacing.s8,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: texts.bodyLarge.copyWith(
                      color: colors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (summary != null) Text(summary, style: texts.caption),
              ],
            ),
            if (working) ...[
              SlotGrid(slots: day.slots, onTap: onTap),
              SlotLegend(availabilityKnown: day.availabilityKnown),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
                child: Column(
                  spacing: AppSpacing.s6,
                  children: [
                    Text(
                      day.kind == DayKind.leave
                          ? 'sched_leave_title'.tr()
                          : 'sched_off_title'.tr(),
                      textAlign: TextAlign.center,
                      style: texts.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'sched_off_text'.tr(),
                      textAlign: TextAlign.center,
                      style: texts.caption,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ScheduleLoading extends StatelessWidget {
  const ScheduleLoading({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'sched_loading'.tr(),
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          SkeletonBlock(height: 72),
          SkeletonBlock(height: 64),
          SkeletonBlock(height: 260),
        ],
      ),
    ),
  );
}
