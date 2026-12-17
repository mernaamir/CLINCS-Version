import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';

/// The app's own calendar, in the app language (canvas DatePicker, R66):
/// a month with its arrows, weeks from Sunday, days outside [first] …
/// [last] not tappable. Today has a ring, the chosen day is navy.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    required this.first,
    required this.last,
    required this.today,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final DateTime first;
  final DateTime last;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month = _monthOf(widget.selected ?? widget.first);

  static DateTime _monthOf(DateTime d) => DateTime(d.year, d.month);

  bool get _hasPrevious => _month.isAfter(_monthOf(widget.first));
  bool get _hasNext => _month.isBefore(_monthOf(widget.last));

  void _move(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final colors = context.colors;
    final texts = context.texts;
    final title = '${format.month(_month.month)} ${format.number(_month.year)}';
    // Sunday first, as drawn.
    final lead = _month.weekday % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        Row(
          children: [
            _Arrow(
              icon: AppIcons.back,
              label: 'date_picker_previous'.tr(),
              onTap: _hasPrevious ? () => _move(-1) : null,
            ),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: texts.title.copyWith(color: colors.navy),
              ),
            ),
            _Arrow(
              icon: AppIcons.forward,
              label: 'date_picker_next'.tr(),
              onTap: _hasNext ? () => _move(1) : null,
            ),
          ],
        ),
        Semantics(
          label: title,
          container: true,
          child: Table(
            children: [
              TableRow(
                children: [
                  for (final day in _weekdays())
                    ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          bottom: AppSpacing.s6,
                        ),
                        child: Text(
                          day,
                          textAlign: TextAlign.center,
                          style: texts.label.copyWith(color: colors.muted),
                        ),
                      ),
                    ),
                ],
              ),
              for (var week = 0; week * 7 < lead + days; week++)
                TableRow(
                  children: [
                    for (var col = 0; col < 7; col++)
                      _cell(context, week * 7 + col - lead + 1, days, format),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, int day, int days, AppFormat format) {
    if (day < 1 || day > days) return const SizedBox(height: 44);
    final colors = context.colors;
    final date = DateTime(_month.year, _month.month, day);
    final enabled =
        !date.isBefore(dateOnly(widget.first)) &&
        !date.isAfter(dateOnly(widget.last));
    final selected =
        widget.selected != null && isSameDay(widget.selected!, date);
    final isToday = isSameDay(widget.today, date);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: selected,
        label: format.date(date, withWeekday: true),
        excludeSemantics: true,
        child: Material(
          color: selected ? colors.navy : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
            side: isToday && !selected
                ? BorderSide(color: colors.iconSoft, width: 1.5)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.control),
            onTap: enabled ? () => widget.onSelected(date) : null,
            child: SizedBox(
              height: 40,
              child: Center(
                child: Text(
                  format.number(day),
                  style: context.texts.body.copyWith(
                    color: selected
                        ? context.scheme.onPrimary
                        : enabled
                        ? (isToday ? colors.navy : colors.ink)
                        : colors.disabled,
                    fontWeight: selected || isToday
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Sunday first, as drawn.
  static List<String> _weekdays() => [
    'date_short_sunday'.tr(),
    'date_short_monday'.tr(),
    'date_short_tuesday'.tr(),
    'date_short_wednesday'.tr(),
    'date_short_thursday'.tr(),
    'date_short_friday'.tr(),
    'date_short_saturday'.tr(),
  ];
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.control),
      onTap: onTap,
      child: SizedBox.square(
        dimension: AppSizes.minTapTarget,
        child: Icon(
          icon,
          size: 20,
          color: onTap == null ? context.colors.disabled : context.colors.navy,
        ),
      ),
    ),
  );
}
