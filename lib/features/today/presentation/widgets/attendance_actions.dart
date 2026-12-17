import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

/// The buttons under an appointment row: "Attended" / "Not attended"
/// once it has started (R16), or «تراجع» after it was marked here.
class AttendanceActions extends StatelessWidget {
  const AttendanceActions({
    required this.appointment,
    required this.due,
    required this.marked,
    this.stretch = false,
    super.key,
  });

  final Appointment appointment;

  /// Started and still "Confirmed".
  final bool due;

  /// Marked on this screen, so it can be undone.
  final bool marked;

  /// Two equal buttons (Attendance page); otherwise they hug their labels.
  final bool stretch;

  /// Null when the row has nothing to do.
  static AttendanceActions? maybe({
    required Appointment appointment,
    required DateTime now,
    required Set<String> markedIds,
    bool stretch = false,
  }) {
    final due = appointment.needsAttendance(now);
    final marked = markedIds.contains(appointment.id);
    if (!due && !marked) return null;
    return AttendanceActions(
      appointment: appointment,
      due: due,
      marked: marked,
      stretch: stretch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.select(
      (TodayCubit cubit) =>
          cubit.state.savingAttendance.contains(appointment.id),
    );
    final disabledReason = saving ? 'common_loading'.tr() : null;
    if (!due) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppButton(
          label: 'common_undo'.tr(),
          variant: AppButtonVariant.tertiary,
          size: AppButtonSize.small,
          expand: false,
          disabledReason: disabledReason,
          onPressed: () => _undo(context.read<TodayCubit>(), context),
        ),
      );
    }
    final attended = AppButton(
      label: 'appt_mark_attended'.tr(),
      variant: AppButtonVariant.success,
      size: AppButtonSize.small,
      expand: stretch,
      disabledReason: disabledReason,
      onPressed: () => _mark(context, AppointmentStatus.attended),
    );
    final notAttended = AppButton(
      label: 'appt_mark_not_attended'.tr(),
      variant: AppButtonVariant.neutral,
      size: AppButtonSize.small,
      expand: stretch,
      disabledReason: disabledReason,
      onPressed: () => _mark(context, AppointmentStatus.notAttended),
    );
    if (stretch) {
      return Row(
        spacing: AppSpacing.s8,
        children: [
          Expanded(child: attended),
          Expanded(child: notAttended),
        ],
      );
    }
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [attended, notAttended],
    );
  }

  Future<void> _mark(BuildContext context, AppointmentStatus status) async {
    final cubit = context.read<TodayCubit>();
    final failure = await cubit.markAttendance(appointment.id, status);
    if (!context.mounted || cubit.state.branchId != appointment.branchId) {
      return;
    }
    if (failure == null && !cubit.state.marked.containsKey(appointment.id)) {
      return;
    }
    final name = {'name': appointment.patientName};
    AppToast.show(
      context,
      message: failure != null
          ? _message(failure)
          : (status == AppointmentStatus.attended
                ? 'today_marked_attended'.tr(namedArgs: name)
                : 'today_marked_not_attended'.tr(namedArgs: name)),
      onUndo: failure == null ? () => _undo(cubit, context) : null,
    );
  }

  Future<void> _undo(TodayCubit cubit, BuildContext context) async {
    if (cubit.isClosed || cubit.state.branchId != appointment.branchId) return;
    final failure = await cubit.undoAttendance(appointment.id);
    if (failure != null &&
        context.mounted &&
        cubit.state.branchId == appointment.branchId) {
      AppToast.show(context, message: _message(failure));
    }
  }

  String _message(Failure failure) => failure is ConflictFailure
      ? 'attendance_conflict'.tr()
      : failure.localizedMessage;
}
