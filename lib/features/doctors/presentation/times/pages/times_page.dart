import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/week_editor.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/widgets/leave_sheet.dart';

/// «أوقات المواعيد» (canvas Times, R21, R22): pick a doctor, then edit
/// their weekly starts and their leave.
class TimesPage extends StatelessWidget {
  const TimesPage({required this.subtitle, super.key});

  /// "[clinic] – [branch]".
  final String subtitle;

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(title: 'more_times_title'.tr(), subtitle: subtitle),
    body: BlocConsumer<TimesCubit, TimesState>(
      listenWhen: (a, b) => b.saveFailure != null && a.saveFailure == null,
      listener: (context, state) =>
          AppToast.show(context, message: state.saveFailure.messageOrUnknown),
      builder: (context, state) => switch (state.status) {
        LoadStatus.loading => const Padding(
          padding: EdgeInsets.all(AppSpacing.screenGutter),
          child: SkeletonList(),
        ),
        LoadStatus.failure => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenGutter),
          children: [
            EmptyState(
              icon: AppIcons.alert,
              title: state.failure.messageOrUnknown,
              actionLabel: 'common_retry'.tr(),
              onAction: () => context.read<TimesCubit>().retry(),
            ),
          ],
        ),
        LoadStatus.ready => _Ready(state: state),
      },
    ),
  );
}

class _Ready extends StatelessWidget {
  const _Ready({required this.state});

  final TimesState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TimesCubit>();
    final doctor = state.doctor;
    final texts = context.texts;
    final colors = context.colors;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 24),
      children: [
        Text(
          'times_intro'.tr(),
          style: texts.body.copyWith(color: colors.inkSoft),
        ),
        const SizedBox(height: AppSpacing.s14),
        if (doctor == null)
          EmptyState(icon: AppIcons.doctors, title: 'sched_no_doctors'.tr())
        else ...[
          _DoctorPicker(state: state),
          const SizedBox(height: AppSpacing.s12),
          if (_currentLeave(cubit.today) case final leave?) ...[
            _LeaveBanner(doctor: doctor, until: leave.to),
            const SizedBox(height: AppSpacing.s12),
          ],
          FormSection(
            title: 'times_week'.tr(),
            spacing: AppSpacing.s8,
            children: [
              WeekEditor(
                week: state.week,
                edits: cubit,
                doctorName: localName(context, doctor.name),
                onCopied: () =>
                    AppToast.show(context, message: 'times_copied'.tr()),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: colors.neutralSoft)),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: AppSpacing.s8),
                  child: Text(
                    'times_week_note'.tr(),
                    style: texts.caption.copyWith(color: colors.inkSoft),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.cardGap),
          FormSection(
            title: 'times_leaves'.tr(),
            subtitle: 'times_leaves_sub'.tr(),
            spacing: AppSpacing.s10,
            children: [
              for (final leave in state.leaves)
                _LeaveRow(
                  doctor: doctor,
                  leave: leave,
                  bookings: state.bookingsIn(leave.from, leave.to),
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                  label: 'times_leave_new'.tr(),
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.medium,
                  expand: false,
                  onPressed: () => showLeaveSheet(context, doctor: doctor),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Leave? _currentLeave(DateTime today) =>
      state.leaves.where((l) => l.covers(today)).firstOrNull;
}

/// The doctors side by side (canvas Times: a radio group). Each card says
/// the speciality, or how many when there are more.
class _DoctorPicker extends StatelessWidget {
  const _DoctorPicker({required this.state});

  final TimesState state;

  String _sub(BuildContext context, DoctorProfile doctor) {
    final ids = [for (final m in doctor.memberships) m.specialityId];
    if (ids.length == 1) {
      final speciality = state.catalogue.speciality(ids.single);
      return speciality == null ? '' : localName(context, speciality.name);
    }
    return 'times_specialities'.plural(
      ids.length,
      args: [AppFormat.of(context).number(ids.length)],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final primary = context.scheme.primary;
    final radius = BorderRadius.circular(AppRadius.control);
    return Semantics(
      label: 'times_doctor'.tr(),
      container: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              for (final d in state.catalogue.doctors)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 150,
                    maxWidth: 200,
                  ),
                  child: Semantics(
                    inMutuallyExclusiveGroup: true,
                    checked: d.id == state.selectedId,
                    button: true,
                    child: Material(
                      color: context.scheme.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: radius,
                        side: d.id == state.selectedId
                            ? BorderSide(color: primary, width: 2)
                            : BorderSide.none,
                      ),
                      child: InkWell(
                        borderRadius: radius,
                        onTap: () => context.read<TimesCubit>().select(d.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s10,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                doctorLabel(context, d.name),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: texts.body.copyWith(
                                  fontWeight: d.id == state.selectedId
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                              Text(
                                _sub(context, d),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: texts.caption.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «الطبيب في إجازة لين …» when a leave covers today.
class _LeaveBanner extends StatelessWidget {
  const _LeaveBanner({required this.doctor, required this.until});

  final DoctorProfile doctor;
  final DateTime until;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final date = AppFormat.of(context).date(until, withWeekday: true);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.warningSoft,
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s14,
            vertical: AppSpacing.s10,
          ),
          child: Row(
            spacing: AppSpacing.s10,
            children: [
              Icon(AppIcons.date, size: 18, color: colors.warning),
              Expanded(
                child: Text(
                  doctor.gender == Gender.female
                      ? 'times_on_leave_female'.tr(namedArgs: {'date': date})
                      : 'times_on_leave'.tr(namedArgs: {'date': date}),
                  style: context.texts.caption.copyWith(
                    color: colors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One leave: its dates, how many bookings fall on them and «المواعيد»,
/// or «بلا مواعيد»; the trash icon deletes it.
class _LeaveRow extends StatelessWidget {
  const _LeaveRow({
    required this.doctor,
    required this.leave,
    required this.bookings,
  });

  final DoctorProfile doctor;
  final Leave leave;
  final LeaveBookings bookings;

  Future<void> _delete(BuildContext context) async {
    final deleted = 'times_leave_deleted'.tr();
    final failure = await context.read<TimesCubit>().deleteLeave(leave.id);
    if (!context.mounted) return;
    AppToast.show(context, message: failure?.localizedMessage ?? deleted);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final format = AppFormat.of(context);
    final title = leave.oneDay
        ? 'times_leave_day'.tr(
            namedArgs: {'date': format.date(leave.from, withWeekday: true)},
          )
        : leaveRange(context, leave.from, leave.to);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.page,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s6,
          children: [
            Row(
              spacing: AppSpacing.s10,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: texts.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'times_leave_delete'.tr(),
                  onPressed: () => _delete(context),
                  icon: Icon(AppIcons.delete, size: 18, color: colors.inkSoft),
                ),
              ],
            ),
            if (bookings.isEmpty)
              Text(
                'times_leave_none'.tr(),
                style: texts.caption.copyWith(color: colors.success),
              )
            else ...[
              Text(
                'times_leave_counts'.tr(
                  namedArgs: {
                    'app': format.number(bookings.app.length),
                    'phone': format.number(bookings.phone.length),
                  },
                ),
                style: texts.caption.copyWith(color: colors.inkSoft),
              ),
              AppButton(
                label: 'times_leave_bookings'.tr(),
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.small,
                expand: false,
                onPressed: () =>
                    showLeaveSheet(context, doctor: doctor, saved: leave),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
