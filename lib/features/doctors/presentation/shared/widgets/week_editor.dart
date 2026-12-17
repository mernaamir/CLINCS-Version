import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/week_times.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/week_guard.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/time_sheet.dart';

/// «نسخ أوقات الأحد لكل الأيام» and the week's days (canvas DoctorForm and
/// Times). Adding or changing a start opens [showTimeSheet].
class WeekEditor extends StatelessWidget {
  const WeekEditor({
    required this.week,
    required this.edits,
    required this.doctorName,
    this.onCopied,
    super.key,
  });

  final Week week;
  final WeekEditing edits;

  /// «د. …» in the sheet; null for a doctor not saved yet.
  final String? doctorName;

  /// After Sunday was copied (the Times page shows a toast).
  final VoidCallback? onCopied;

  static void refused(BuildContext context, WeekRefusal refusal) =>
      AppToast.show(
        context,
        message: switch (refusal) {
          WeekRefusal.booked => 'times_booked'.tr(),
          WeekRefusal.bookedCopy => 'times_booked_copy'.tr(),
        },
      );

  void _check(BuildContext context, WeekRefusal? refusal) {
    if (refusal != null) refused(context, refusal);
  }

  Future<void> _pick(BuildContext context, int day, {int? from}) async {
    if (from != null && edits.isBooked(day, from)) {
      // Asking first: a booked start does not open the sheet.
      refused(context, WeekRefusal.booked);
      return;
    }
    final minute = await showTimeSheet(
      context,
      dayName: weekDayName(context, day),
      doctorName: doctorName,
      taken: week[day].starts,
      initial: from,
    );
    if (minute == null || !context.mounted) return;
    if (from == null) {
      edits.addStart(day, minute);
    } else {
      _check(context, edits.replaceStart(day, from, minute));
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s8,
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppButton(
          label: 'doctor_form_copy_sunday'.tr(),
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.small,
          expand: false,
          onPressed: () {
            final refusal = edits.copySunday();
            if (refusal != null) {
              refused(context, refusal);
            } else {
              onCopied?.call();
            }
          },
        ),
      ),
      WeekTimes(
        days: [
          for (var d = 0; d < week.length; d++)
            WeekTimesDay(
              name: weekDayName(context, d),
              working: week[d].working,
              times: [for (final m in week[d].starts) startLabel(context, m)],
            ),
        ],
        onWorkingChanged: (day, working) =>
            _check(context, edits.setWorking(day, working: working)),
        onTimeTap: (day, i) => _pick(context, day, from: week[day].starts[i]),
        onTimeDelete: (day, i) =>
            _check(context, edits.removeStart(day, week[day].starts[i])),
        onAdd: (day) => _pick(context, day),
      ),
    ],
  );
}
