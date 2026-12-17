import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/time_sheet.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';

/// «أوقات عمل العيادة» (canvas Profile, R51): each day open or closed,
/// with one or more periods. A period that ends before it starts, or two
/// that overlap, are marked at once.
class OpeningHoursEditor extends StatelessWidget {
  const OpeningHoursEditor({
    required this.hours,
    required this.cubit,
    super.key,
  });

  final OpeningHours hours;
  final ProfileCubit cubit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (day, periods) in hours.indexed)
        DecoratedBox(
          decoration: BoxDecoration(
            border: day == 0
                ? null
                : Border(top: BorderSide(color: context.colors.neutralSoft)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
            child: _Day(day: day, periods: periods, cubit: cubit),
          ),
        ),
    ],
  );
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.periods, required this.cubit});

  final int day;
  final List<Period> periods;
  final ProfileCubit cubit;

  Future<int?> _pick(
    BuildContext context, {
    required bool start,
    int? initial,
  }) {
    final name = weekDayName(context, day);
    return showClockSheet(
      context,
      title: start
          ? 'profile_period_from'.tr(namedArgs: {'day': name})
          : 'profile_period_to'.tr(namedArgs: {'day': name}),
      initial: initial,
      action: (time) => time == null
          ? 'profile_period_choose'.tr()
          : 'profile_period_pick'.tr(namedArgs: {'time': time}),
    );
  }

  /// «+ فترة» and «فتح اليوم»: the start, then the end.
  Future<void> _add(BuildContext context) async {
    final from = await _pick(context, start: true);
    if (from == null || !context.mounted) return;
    final to = await _pick(context, start: false);
    if (to == null) return;
    cubit.addPeriod(day, Period(from, to));
  }

  Future<void> _change(
    BuildContext context,
    int index, {
    required bool start,
  }) async {
    final period = periods[index];
    final minute = await _pick(
      context,
      start: start,
      initial: start ? period.from : period.to,
    );
    if (minute == null) return;
    cubit.replacePeriod(
      day,
      index,
      start ? Period(minute, period.to) : Period(period.from, minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final open = periods.isNotEmpty;
    final problem = periodProblem(periods);
    final name = weekDayName(context, day);
    return Semantics(
      container: true,
      label: name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: context.texts.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: open ? colors.successSoft : colors.neutralSoft,
                  borderRadius: BorderRadius.circular(AppRadius.badge),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s2,
                  ),
                  child: Text(
                    open ? 'profile_day_open'.tr() : 'profile_day_closed'.tr(),
                    style: context.texts.label.copyWith(
                      color: open ? colors.success : colors.inkSoft,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          for (final (i, p) in periods.indexed)
            Row(
              spacing: AppSpacing.s6,
              children: [
                Expanded(
                  child: _TimeBox(
                    label: 'profile_period_from'.tr(namedArgs: {'day': name}),
                    minute: p.from,
                    onTap: () => _change(context, i, start: true),
                  ),
                ),
                ExcludeSemantics(
                  child: Text('–', style: TextStyle(color: colors.muted)),
                ),
                Expanded(
                  child: _TimeBox(
                    label: 'profile_period_to'.tr(namedArgs: {'day': name}),
                    minute: p.to,
                    error:
                        p.to <= p.from ||
                        problem == PeriodProblem.overlap &&
                            periods.any((o) => o != p && o.overlaps(p)),
                    onTap: () => _change(context, i, start: false),
                  ),
                ),
                SizedBox.square(
                  dimension: AppSizes.minTapTarget,
                  child: IconButton(
                    tooltip: 'profile_delete_period'.tr(),
                    icon: Icon(AppIcons.close, size: 16, color: colors.muted),
                    onPressed: () => cubit.removePeriod(day, i),
                  ),
                ),
              ],
            ),
          if (problem != null)
            FieldError(
              problem == PeriodProblem.order
                  ? 'profile_period_order'.tr()
                  : 'profile_period_overlap'.tr(),
            ),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s6,
            children: [
              if (open)
                AppButton(
                  label: 'profile_add_period'.tr(),
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  expand: false,
                  onPressed: () => _add(context),
                ),
              AppButton(
                label: open
                    ? 'profile_close_day'.tr()
                    : 'profile_open_day'.tr(),
                variant: AppButtonVariant.neutral,
                size: AppButtonSize.small,
                expand: false,
                onPressed: open
                    ? () => cubit.closeDay(day)
                    : () => _add(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One end of a period: a 40 high box that opens the time sheet.
class _TimeBox extends StatelessWidget {
  const _TimeBox({
    required this.label,
    required this.minute,
    required this.onTap,
    this.error = false,
  });

  final String label;
  final int minute;
  final VoidCallback onTap;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    final time = startLabel(context, minute);
    return Semantics(
      button: true,
      label: '$label, $time',
      excludeSemantics: true,
      child: Material(
        color: context.scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: error ? colors.danger : colors.controlLine,
            width: error ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(time, style: context.texts.body),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
