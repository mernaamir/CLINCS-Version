import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/pages/phone_booking_page.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/pages/schedule_page.dart';

/// Schedule for the selected branch. The status bar stays on Today
/// (owner: PublishBar where the canvas draws it; Schedule has none).
class ShellSchedulePage extends StatelessWidget {
  const ShellSchedulePage({super.key});

  static const _root = AppRoutes.schedule;

  @override
  Widget build(BuildContext context) {
    final lifecycle = context.select<BranchCubit, BranchLifecycle?>(
      (c) => c.state.selected?.lifecycle,
    );
    ScheduleNotice unpublished(String line) =>
        (title: 'sched_branch_unpublished'.tr(), text: line);
    return SchedulePage(
      now: sl<Clock>().now,
      // Canvas prototype: a branch that is not open to patients has no
      // schedule, and says why.
      notice: switch (lifecycle) {
        BranchLifecycle.review => unpublished('sched_branch_review'.tr()),
        BranchLifecycle.approved => unpublished('sched_branch_approved'.tr()),
        BranchLifecycle.rejected => unpublished('sched_branch_rejected'.tr()),
        BranchLifecycle.draft => unpublished('sched_branch_draft'.tr()),
        BranchLifecycle.deleted => (
          title: 'sched_branch_deleted_title'.tr(),
          text: 'sched_branch_deleted_text'.tr(),
        ),
        // ASSUMPTION(design): the prototype shows a frozen branch's
        // Schedule as paused, not its starts (ADR 0013).
        BranchLifecycle.frozen => (
          title: 'sched_branch_frozen_title'.tr(),
          text: 'sched_branch_frozen_text'.tr(),
        ),
        _ => null,
      },
      onOpenPhoneBooking: (args) => context.push<PhoneBookingResult>(
        '$_root/${AppRoutes.phoneBooking}',
        extra: args,
      ),
    );
  }
}
