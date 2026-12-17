import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/grouped_card.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/segmented_control.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_state.dart';
import 'package:urclinic_clinic_app/features/today/presentation/widgets/today_parts.dart';

enum AttendanceTab { pending, all }

/// «الحضور» (canvas Attendance): what still needs marking, or every
/// appointment today. Opened from the counter and from "Continue".
class AttendancePage extends StatefulWidget {
  const AttendancePage({required this.now, super.key});

  final DateTime Function() now;

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  // R72: opens on what needs marking.
  var _tab = AttendanceTab.pending;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<TodayCubit>().refresh(fromServer: true));
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now();
    final format = AppFormat.of(context);
    return HeaderLayout(
      header: NestedHeader(
        title: 'attendance_title'.tr(),
        subtitle: 'attendance_subtitle'.tr(
          namedArgs: {'date': format.date(now, withWeekday: true)},
        ),
      ),
      body: BlocBuilder<TodayCubit, TodayState>(
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading => const Padding(
            padding: EdgeInsets.all(AppSpacing.s16),
            child: SkeletonList(),
          ),
          LoadStatus.failure => ListView(
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              EmptyState(
                icon: AppIcons.alert,
                title: state.failure.messageOrUnknown,
                actionLabel: 'common_retry'.tr(),
                onAction: () => context.read<TodayCubit>().retry(),
              ),
            ],
          ),
          LoadStatus.ready => _list(context, state, widget.now(), format),
        },
      ),
    );
  }

  Widget _list(
    BuildContext context,
    TodayState state,
    DateTime now,
    AppFormat format,
  ) {
    final marked = state.marked.keys.toSet();
    // A row marked here stays until the next visit, so it can be undone.
    final pending = [
      for (final a in state.started(now))
        if (a.needsAttendance(now) || marked.contains(a.id)) a,
    ];
    final shown = _tab == AttendanceTab.pending ? pending : state.listed;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        SegmentedControl<AttendanceTab>(
          semanticLabel: 'attendance_tabs_label'.tr(),
          options: [
            (AttendanceTab.pending, 'attendance_tab_pending'.tr()),
            (AttendanceTab.all, 'attendance_tab_all'.tr()),
          ],
          counts: {AttendanceTab.pending: state.needingAttendance(now).length},
          selected: _tab,
          onChanged: (tab) => setState(() => _tab = tab),
        ),
        const SizedBox(height: AppSpacing.s14),
        if (shown.isEmpty)
          _tab == AttendanceTab.pending
              ? EmptyState(
                  icon: AppIcons.done,
                  title: 'attendance_done_title'.tr(),
                  message: 'attendance_done_body'.tr(),
                )
              : EmptyState(icon: AppIcons.date, title: 'today_empty_title'.tr())
        else
          GroupedCard(
            children: [
              for (final a in shown)
                TodayAppointmentRow(
                  key: ValueKey(a.id),
                  appointment: a,
                  now: now,
                  markedIds: marked,
                  stretchActions: true,
                  note: _opensAt(a, now, format),
                ),
            ],
          ),
        const SizedBox(height: AppSpacing.s14),
        Text(
          'attendance_footer'.tr(),
          style: context.texts.caption.copyWith(color: context.colors.muted),
        ),
      ],
    );
  }

  /// «تحديد الحضور يتفعل الساعة ٧:٠٠ مساءً» on a coming appointment.
  static String? _opensAt(Appointment a, DateTime now, AppFormat format) =>
      a.isPhone || a.hasStarted(now)
      ? null
      : 'attendance_opens_at'.tr(namedArgs: {'time': format.time(a.at)});
}
