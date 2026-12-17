import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/grouped_card.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/text/bidi_isolate.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_state.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/widgets/all_appointments_parts.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';

/// The range as a list (canvas AllAppointments, «من – إلى»): a card per
/// day, a row per appointment with its time, the patient, the doctor and
/// the status. A cancelled one is struck out in red (R12).
class RangeList extends StatelessWidget {
  const RangeList({required this.groups, required this.today, super.key});

  final List<AppointmentDay> groups;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    return Semantics(
      container: true,
      label: 'all_list_label'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          for (final group in groups)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s6,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    DateUtils.isSameDay(group.date, today)
                        ? 'all_group_today'.tr(
                            namedArgs: {
                              'date': format.date(
                                group.date,
                                withWeekday: true,
                              ),
                            },
                          )
                        : format.date(group.date, withWeekday: true),
                    style: context.texts.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GroupedCard(
                  children: [
                    for (final a in group.items)
                      _RangeRow(appointment: a, format: format),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RangeRow extends StatelessWidget {
  const _RangeRow({required this.appointment, required this.format});

  final Appointment appointment;
  final AppFormat format;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final a = appointment;
    final cancelled = a.status == AppointmentStatus.cancelled;
    final look = appointmentLook(a);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s12,
        children: [
          SizedBox(
            width: 52,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  format.clock(a.at),
                  style: texts.body.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  format.period(a.at),
                  style: texts.micro.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s2,
              children: [
                Text(
                  a.patientName,
                  style: texts.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cancelled ? colors.danger : colors.ink,
                    decoration: cancelled ? TextDecoration.lineThrough : null,
                    decorationColor: colors.danger,
                  ),
                ),
                Text(
                  'appt_doctor_line'.tr(
                    namedArgs: {
                      'doctor': BidiIsolate.auto(
                        a.doctorName.of(format.languageCode),
                      ),
                      'speciality': a.speciality.of(format.languageCode),
                    },
                  ),
                  style: texts.caption.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          StatusBadge(label: look.label, tone: look.tone),
        ],
      ),
    );
  }
}
