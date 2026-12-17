import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_profile_page.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/pages/today_page.dart';

/// Today for the selected branch, with its status bar on top.
class ShellTodayPage extends StatelessWidget {
  const ShellTodayPage({super.key});

  static const _root = AppRoutes.today;

  @override
  Widget build(BuildContext context) {
    final branches = context.watch<BranchCubit>().state;
    final lifecycle = branches.selected?.lifecycle;
    void push(String page) => context.push('$_root/$page');
    return TodayPage(
      now: sl<Clock>().now,
      top: const ShellStatusBar(root: _root),
      onRetry: branches.selectedId == null
          ? context.read<BranchCubit>().load
          : null,
      // Canvas prototype: a branch that is not open to patients has no
      // appointments, and says why.
      closedMessage: switch (lifecycle) {
        BranchLifecycle.review ||
        BranchLifecycle.approved ||
        BranchLifecycle.rejected => 'today_branch_unpublished'.tr(),
        BranchLifecycle.draft => 'today_branch_draft'.tr(),
        BranchLifecycle.deleted => 'today_branch_deleted'.tr(),
        null when branches.status == LoadStatus.ready =>
          'workspace_no_branches'.tr(),
        _ => null,
      },
      // R44: a frozen branch keeps the appointments already booked.
      emptyMessage: lifecycle == BranchLifecycle.frozen
          ? 'today_branch_frozen'.tr()
          : null,
      onOpenSchedule: () => context.go(AppRoutes.schedule),
      onOpenAttendance: () => push(AppRoutes.attendance),
      onOpenEmergency: () => context.go(AppRoutes.emergency),
      onOpenAllAppointments: () => push(AppRoutes.allAppointments),
    );
  }
}
