import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/appointment_actions.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/widgets/appointment_text.dart';
import 'package:urclinic_clinic_app/features/today/presentation/widgets/cancel_sheet.dart';

/// What closed the details sheet.
enum AppointmentSheetResult { cancelled, slotOpened }

/// «٧:٣٠ مساءً، الأحد ١ نوفمبر» in the app language.
String appointmentWhen(Appointment a, AppFormat format) => 'appt_when'.tr(
  namedArgs: {
    'date': format.date(a.at, withWeekday: true),
    'time': format.time(a.at),
  },
);

/// Opens an appointment (R65, canvas AppointmentSheet; PhoneDetails for a
/// phone booking) and shows the toast for what was done in it. [actions]
/// default to Today's.
Future<void> openAppointment(
  BuildContext context,
  Appointment appointment,
  DateTime now, {
  AppointmentActions? actions,
  bool showActions = true,
}) async {
  final cubit = actions ?? context.read<TodayCubit>();
  final result = await showAppSheet<AppointmentSheetResult>(
    context: context,
    title: appointment.patientName,
    subtitle: appointment.isDependant
        ? 'appt_dependant'.tr(
            namedArgs: {
              'holder': appointment.holderName!,
              'relation': appointment.holderRelation ?? '',
            },
          )
        : null,
    lead: AppointmentSheetLead(appointment: appointment, now: now),
    builder: (_) => RepositoryProvider<AppointmentActions>.value(
      value: cubit,
      child: AppointmentDetails(
        appointment: appointment,
        showActions: showActions,
      ),
    ),
  );
  if (!context.mounted || result == null) return;
  AppToast.show(
    context,
    message: switch (result) {
      AppointmentSheetResult.cancelled => 'cancel_done'.tr(),
      AppointmentSheetResult.slotOpened => 'appt_slot_opened'.tr(),
    },
  );
}

/// The line over the name: booking number (or "Phone booking") and the
/// status.
class AppointmentSheetLead extends StatelessWidget {
  const AppointmentSheetLead({
    required this.appointment,
    required this.now,
    super.key,
  });

  final Appointment appointment;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final (label, tone) = appointmentStatus(appointment, now);
    return Row(
      spacing: AppSpacing.s8,
      children: [
        if (appointment.isPhone)
          StatusBadge(label: 'appt_phone_booking'.tr(), tone: StatusTone.phone)
        else
          Text(
            'appt_number'.tr(
              namedArgs: {'number': format.number(appointment.number ?? 0)},
            ),
            style: context.texts.caption.copyWith(color: context.colors.muted),
          ),
        StatusBadge(label: label, tone: tone),
      ],
    );
  }
}

/// The inside of the appointment sheet. Public for goldens.
class AppointmentDetails extends StatelessWidget {
  const AppointmentDetails({
    required this.appointment,
    this.showActions = true,
    super.key,
  });

  final Appointment appointment;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final format = AppFormat.of(context);
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        _WhenCard(appointment: a),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s10,
          children: [
            if (a.birthDate != null)
              _Field(
                label: 'appt_birth_date'.tr(),
                value: Text(
                  format.date(a.birthDate!, withYear: true),
                  style: context.texts.body,
                ),
              ),
            if (a.phone != null)
              _Field(
                label: a.isPhone ? 'appt_phone'.tr() : 'appt_contact'.tr(),
                value: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      format.phone(a.phone!),
                      style: context.texts.body.copyWith(
                        color: context.scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // R14: the contact is always the holder's number.
                    if (!a.isPhone)
                      Text(
                        'appt_contact_note'.tr(),
                        style: context.texts.caption,
                      ),
                  ],
                ),
              ),
          ],
        ),
        if (a.isPhone) ...[
          Text(
            'appt_phone_note'.tr(),
            style: context.texts.caption.copyWith(color: colors.inkSoft),
          ),
          if (showActions)
            AppButton(
              label: 'appt_open_slot'.tr(),
              variant: AppButtonVariant.neutral,
              size: AppButtonSize.medium,
              onPressed: () => _openSlot(context),
            ),
        ] else ...[
          if (a.answers.isNotEmpty || a.reports.isNotEmpty)
            _MedicalFile(appointment: a),
          // R65, R17: only a confirmed appointment can be cancelled.
          if (showActions && a.status == AppointmentStatus.confirmed)
            AppButton(
              label: 'appt_cancel'.tr(),
              variant: AppButtonVariant.destructiveSoft,
              size: AppButtonSize.medium,
              onPressed: () => _cancel(context),
            ),
        ],
      ],
    );
  }

  Future<void> _cancel(BuildContext context) async {
    final done = await showCancelSheet(context, appointment);
    if (done && context.mounted) {
      Navigator.of(context).pop(AppointmentSheetResult.cancelled);
    }
  }

  Future<void> _openSlot(BuildContext context) async {
    final failure = await context.read<AppointmentActions>().openPhoneSlot(
      appointment.id,
    );
    if (!context.mounted) return;
    if (failure != null) {
      AppToast.show(context, message: failure.localizedMessage);
      return;
    }
    Navigator.of(context).pop(AppointmentSheetResult.slotOpened);
  }
}

class _WhenCard extends StatelessWidget {
  const _WhenCard({required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s12,
        children: [
          Icon(AppIcons.date, size: 20, color: colors.navy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s2,
              children: [
                Text(
                  appointmentWhen(appointment, AppFormat.of(context)),
                  style: context.texts.body.copyWith(
                    color: colors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  doctorLine(appointment, AppFormat.of(context)),
                  style: context.texts.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A label column and its value (canvas: a 112 label column).
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s12,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: context.texts.body.copyWith(color: context.colors.muted),
          ),
        ),
        Expanded(child: value),
      ],
    ),
  );
}

/// Health answers and uploaded reports, for the booked branch only (R15).
class _MedicalFile extends StatelessWidget {
  const _MedicalFile({required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: colors.page,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          Row(
            spacing: AppSpacing.s8,
            children: [
              Icon(AppIcons.file, size: 18, color: colors.navy),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'appt_medical_title'.tr(),
                    style: texts.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              Text('appt_medical_note'.tr(), style: texts.caption),
            ],
          ),
          for (final answer in appointment.answers)
            MergeSemantics(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s10,
                  vertical: AppSpacing.s6,
                ),
                decoration: BoxDecoration(
                  color: answer.yes ? colors.warningSoft : null,
                  borderRadius: BorderRadius.circular(AppRadius.badge),
                ),
                child: Row(
                  spacing: AppSpacing.s8,
                  children: [
                    Expanded(
                      child: Text(
                        answer.question,
                        style: texts.caption.copyWith(
                          color: answer.yes ? colors.warning : colors.ink,
                        ),
                      ),
                    ),
                    Text(
                      answer.yes
                          ? 'appt_answer_yes'.tr()
                          : 'appt_answer_no'.tr(),
                      style: texts.caption.copyWith(
                        color: answer.yes ? colors.warning : colors.muted,
                        fontWeight: answer.yes ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (appointment.reports.isNotEmpty) ...[
            Divider(height: 1, color: colors.neutralSoft),
            // ASSUMPTION(design): «فتح» has no target yet, so the report
            // shows without it (STATUS D-024).
            for (final report in appointment.reports)
              MergeSemantics(
                child: Row(
                  spacing: AppSpacing.s8,
                  children: [
                    Icon(AppIcons.file, size: 18, color: colors.muted),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(report.title, style: texts.caption),
                          Text(
                            'appt_report_note'.tr(
                              namedArgs: {'kind': report.kind},
                            ),
                            style: texts.micro.copyWith(color: colors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
