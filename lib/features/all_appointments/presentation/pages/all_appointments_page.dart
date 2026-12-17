import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_select.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/segmented_control.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_cubit.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_state.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/widgets/all_appointments_parts.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/widgets/closed_times_sheet.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/widgets/range_list.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/widgets/timetable_view.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_parts.dart';

/// «كل المواعيد» (canvas AllAppointments, R12, CM-APPT-08a): the whole
/// branch, one day as a table of doctors by times or a range as a list,
/// filtered by speciality and doctor. Read only, except that a closed
/// time can be opened.
class AllAppointmentsPage extends StatefulWidget {
  const AllAppointmentsPage({required this.subtitle, this.onRetry, super.key});

  /// "[clinic] – [branch]".
  final String subtitle;
  final VoidCallback? onRetry;

  @override
  State<AllAppointmentsPage> createState() => _AllAppointmentsPageState();
}

class _AllAppointmentsPageState extends State<AllAppointmentsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<AllAppointmentsCubit>().refresh(fromServer: true));
  }

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(
      title: 'shell_all_appointments'.tr(),
      subtitle: widget.subtitle,
    ),
    body: BlocBuilder<AllAppointmentsCubit, AllAppointmentsState>(
      builder: (context, state) => _Content(
        state: state,
        onRetry: widget.onRetry ?? context.read<AllAppointmentsCubit>().retry,
      ),
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content({required this.state, required this.onRetry});

  final AllAppointmentsState state;
  final VoidCallback onRetry;

  /// Stands for «كل …» in a filter: a choice has to be a value.
  static const _all = '';

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AllAppointmentsCubit>();
    final code = context.locale.languageCode;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenGutter),
      children: [
        SegmentedControl<AllPeriod>(
          semanticLabel: 'all_period_label'.tr(),
          options: [
            (AllPeriod.day, 'all_period_day'.tr()),
            (AllPeriod.range, 'all_period_range'.tr()),
          ],
          selected: state.period,
          onChanged: cubit.setPeriod,
        ),
        const SizedBox(height: AppSpacing.s12),
        if (state.period == AllPeriod.day)
          DayNavigator(
            date: state.date ?? cubit.today,
            today: cubit.today,
            canGoBack: cubit.canGoBack,
            canGoForward: cubit.canGoForward,
            onBack: () => cubit.shiftDay(-1),
            onForward: () => cubit.shiftDay(1),
            onPick: () async {
              final picked = await _pickDate(context, state.date);
              if (picked != null) await cubit.setDate(picked);
            },
          )
        else
          _RangeFields(state: state),
        const SizedBox(height: AppSpacing.s12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: AppSelect<String>(
                placeholder: 'all_speciality'.tr(),
                caption: 'all_speciality'.tr(),
                options: [
                  (_all, 'all_speciality_all'.tr()),
                  for (final s in state.specialities) (s.ar, s.of(code)),
                ],
                value: state.speciality ?? _all,
                onChanged: (v) => cubit.setSpeciality(v == _all ? null : v),
              ),
            ),
            Expanded(
              child: AppSelect<String>(
                placeholder: 'all_doctor'.tr(),
                caption: 'all_doctor'.tr(),
                options: [
                  (_all, 'all_doctor_all'.tr()),
                  for (final d in state.doctorOptions)
                    (d.id, doctorTitle(context, d)),
                ],
                value: state.doctorId ?? _all,
                onChanged: (v) => cubit.setDoctor(v == _all ? null : v),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s14),
        if (state.status == LoadStatus.loading)
          const SkeletonList()
        else if (state.status == LoadStatus.failure)
          EmptyState(
            icon: AppIcons.alert,
            title: state.failure.messageOrUnknown,
            actionLabel: 'common_retry'.tr(),
            onAction: onRetry,
          )
        else if (state.period == AllPeriod.day)
          _DayResult(state: state)
        else
          _RangeResult(state: state),
      ],
    );
  }

  Future<DateTime?> _pickDate(BuildContext context, DateTime? selected) {
    final cubit = context.read<AllAppointmentsCubit>();
    return showDayPicker(
      context,
      first: cubit.firstDate,
      last: cubit.lastDate,
      today: cubit.today,
      selected: selected,
    );
  }
}

class _RangeFields extends StatelessWidget {
  const _RangeFields({required this.state});

  final AllAppointmentsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AllAppointmentsCubit>();
    Future<DateTime?> pick(DateTime? selected) => showDayPicker(
      context,
      first: cubit.firstDate,
      last: cubit.lastDate,
      today: cubit.today,
      selected: selected,
    );
    final invalid = state.rangeInvalid;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s6,
      children: [
        Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: DateField(
                caption: 'all_from'.tr(),
                date: state.from,
                onTap: () async {
                  final d = await pick(state.from);
                  if (d != null) await cubit.setFrom(d);
                },
              ),
            ),
            Expanded(
              child: DateField(
                caption: 'all_to'.tr(),
                date: state.to,
                hasError: invalid,
                onTap: () async {
                  final d = await pick(state.to);
                  if (d != null) await cubit.setTo(d);
                },
              ),
            ),
          ],
        ),
        if (invalid) FieldError('all_range_error'.tr()),
      ],
    );
  }
}

class _DayResult extends StatelessWidget {
  const _DayResult({required this.state});

  final AllAppointmentsState state;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final rows = state.visibleRows;
    final closed = state.closed.length;
    if (rows.isEmpty) {
      return EmptyState(icon: AppIcons.date, title: 'all_empty_day'.tr());
    }
    final bookings = state.dayBookings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  'all_summary_day'.tr(
                    namedArgs: {
                      'bookings': 'all_bookings'.plural(
                        bookings,
                        args: [format.number(bookings)],
                      ),
                    },
                  ),
                  style: context.texts.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (closed > 0)
              TextButton(
                onPressed: () => showClosedTimes(context),
                child: Text(
                  'all_closed_link'.tr(
                    namedArgs: {'count': format.number(closed)},
                  ),
                ),
              ),
          ],
        ),
        const TimetableLegend(),
        TimetableView(
          doctors: state.visibleDoctors,
          rows: rows,
          bookingsOf: state.rowBookings,
        ),
      ],
    );
  }
}

class _RangeResult extends StatelessWidget {
  const _RangeResult({required this.state});

  final AllAppointmentsState state;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    if (state.rangeInvalid) {
      return EmptyState(
        icon: AppIcons.alert,
        title: 'all_invalid_title'.tr(),
        message: 'all_invalid_text'.tr(),
      );
    }
    final groups = state.groups;
    if (groups.isEmpty) {
      return EmptyState(icon: AppIcons.date, title: 'all_empty_range'.tr());
    }
    final bookings = state.rangeBookings;
    final days = state.rangeDays;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            'all_summary_range'.tr(
              namedArgs: {
                'bookings': 'all_bookings'.plural(
                  bookings,
                  args: [format.number(bookings)],
                ),
                'days': 'all_days'.plural(days, args: [format.number(days)]),
              },
            ),
            style: context.texts.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        RangeList(
          groups: groups,
          today: context.read<AllAppointmentsCubit>().today,
        ),
      ],
    );
  }
}
