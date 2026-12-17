import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/pages/notifications_page.dart';

/// Notifications for the branch chosen in the header.
class ShellNotificationsPage extends StatelessWidget {
  const ShellNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final branches = context.watch<BranchCubit>().state;
    return NotificationsPage(
      branchId: branches.selectedId,
      branchLabel: ShellHeader.labelOf(context, branches),
      now: sl<Clock>().now,
      onOpenEmergency: () => context.go(AppRoutes.emergency),
    );
  }
}
