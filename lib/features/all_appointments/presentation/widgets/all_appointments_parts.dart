import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/month_calendar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_parts.dart';

/// The word and the colour an appointment carries in the table and the
/// list (canvas AllAppointments): its status, or «محجوز عندنا» for a phone
/// booking (R68).
({String label, StatusTone tone}) appointmentLook(Appointment a) {
  if (a.status == AppointmentStatus.cancelled) {
    return (label: 'appt_status_cancelled'.tr(), tone: StatusTone.danger);
  }
  if (a.isPhone) {
    return (label: 'all_legend_phone'.tr(), tone: StatusTone.phone);
  }
  return switch (a.status) {
    AppointmentStatus.attended => (
      label: 'appt_status_attended'.tr(),
      tone: StatusTone.success,
    ),
    AppointmentStatus.notAttended => (
      label: 'appt_status_not_attended'.tr(),
      tone: StatusTone.neutral,
    ),
    _ => (label: 'appt_status_confirmed'.tr(), tone: StatusTone.info),
  };
}

/// The app's calendar in a sheet: a day from [first] to [last].
Future<DateTime?> showDayPicker(
  BuildContext context, {
  required DateTime first,
  required DateTime last,
  required DateTime today,
  required DateTime? selected,
}) => showAppSheet<DateTime>(
  context: context,
  title: 'date_picker_title'.tr(),
  builder: (context) => MonthCalendar(
    first: first,
    last: last,
    today: today,
    selected: selected,
    onSelected: (d) => Navigator.of(context).pop(d),
  ),
);

/// «من» or «إلى»: a small caption over the date; tapping opens the
/// calendar. A red 2 px edge marks the error the page names under it.
class DateField extends StatelessWidget {
  const DateField({
    required this.caption,
    required this.date,
    required this.onTap,
    this.hasError = false,
    super.key,
  });

  final String caption;
  final DateTime? date;
  final VoidCallback onTap;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final format = AppFormat.of(context);
    final value = date == null ? '' : format.date(date!, withYear: true);
    return Semantics(
      button: true,
      label: caption,
      value: value,
      excludeSemantics: true,
      child: Material(
        color: context.scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(
            color: hasError ? colors.danger : colors.controlLine,
            width: hasError ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.control),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.field),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.s12,
                end: AppSpacing.s8,
              ),
              child: Row(
                spacing: AppSpacing.s6,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          caption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.micro.copyWith(
                            color: colors.muted,
                          ),
                        ),
                        Text(
                          value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  Icon(AppIcons.date, size: 18, color: colors.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The arrows and the date between them (canvas AllAppointments): the
/// start-side arrow goes a day back, the end-side one a day on.
class DayNavigator extends StatelessWidget {
  const DayNavigator({
    required this.date,
    required this.today,
    required this.canGoBack,
    required this.canGoForward,
    required this.onBack,
    required this.onForward,
    required this.onPick,
    super.key,
  });

  final DateTime date;
  final DateTime today;
  final bool canGoBack;
  final bool canGoForward;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final format = AppFormat.of(context);
    final isToday = DateUtils.isSameDay(date, today);
    final label = format.date(date, withWeekday: true, withYear: true);
    Widget arrow(
      IconData icon,
      String semantic,
      bool enabled,
      VoidCallback onTap,
    ) => Semantics(
      button: true,
      enabled: enabled,
      label: semantic,
      excludeSemantics: true,
      child: Material(
        color: context.scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(color: colors.controlLine),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.control),
          onTap: enabled ? onTap : null,
          child: SizedBox.square(
            dimension: AppSizes.minTapTarget,
            child: Icon(
              icon,
              size: 20,
              color: enabled ? colors.navy : colors.disabled,
            ),
          ),
        ),
      ),
    );
    return Row(
      spacing: AppSpacing.s8,
      children: [
        arrow(AppIcons.back, 'all_prev_day'.tr(), canGoBack, onBack),
        Expanded(
          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            child: Material(
              color: context.scheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.control),
                side: BorderSide(color: colors.controlLine),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.control),
                onTap: onPick,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.minTapTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s8,
                      vertical: AppSpacing.s6,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isToday)
                          Text(
                            'all_today'.tr(),
                            style: context.texts.micro.copyWith(
                              color: context.scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: context.texts.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        arrow(AppIcons.forward, 'all_next_day'.tr(), canGoForward, onForward),
      ],
    );
  }
}

/// The colour key over the table: the canvas's seven, then «مسكّر» and
/// «فات» (STATUS D-038).
class TimetableLegend extends StatelessWidget {
  const TimetableLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget item(
      String label, {
      Color? fill,
      bool dashed = false,
      bool striped = false,
      bool dash = false,
    }) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        CustomPaint(
          foregroundPainter: dashed ? DashedBox(context.scheme.primary) : null,
          painter: striped ? Stripes(colors.track, colors.neutralSoft) : null,
          child: Container(
            width: 10,
            height: 10,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(3),
            ),
            child: dash
                ? Container(width: 6, height: 1, color: colors.muted)
                : null,
          ),
        ),
        Text(
          label,
          style: context.texts.micro.copyWith(
            color: colors.muted,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
    Color fillOf(StatusTone tone) => tone.colors(colors).$1;
    return ExcludeSemantics(
      child: Wrap(
        spacing: AppSpacing.s14,
        runSpacing: AppSpacing.s6,
        children: [
          item('appt_status_confirmed'.tr(), fill: fillOf(StatusTone.info)),
          item('appt_status_attended'.tr(), fill: fillOf(StatusTone.success)),
          item(
            'appt_status_not_attended'.tr(),
            fill: fillOf(StatusTone.neutral),
          ),
          item('appt_status_cancelled'.tr(), fill: fillOf(StatusTone.danger)),
          item('all_legend_phone'.tr(), fill: fillOf(StatusTone.phone)),
          item('sched_slot_free'.tr(), dashed: true),
          item('all_legend_no_time'.tr(), dash: true),
          item('sched_slot_closed'.tr(), striped: true),
          item('sched_slot_past'.tr(), fill: colors.neutralSoft),
        ],
      ),
    );
  }
}

/// A 1 px dashed outline, radius 8: a free start in the table.
class DashedBox extends CustomPainter {
  const DashedBox(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(AppRadius.badge),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 6) {
        canvas.drawPath(metric.extractPath(d, d + 3), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedBox old) => old.color != color;
}
