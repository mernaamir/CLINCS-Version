import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_state.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/widgets/branch_picker_sheet.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/widgets/branch_status.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';

/// A main tab's page: the shared header over the page body.
class ShellPage extends StatelessWidget {
  const ShellPage({required this.tabRoot, required this.body, super.key});

  /// The tab this page belongs to; pages it opens stay in that tab.
  final String tabRoot;
  final Widget body;

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: ShellHeader(tabRoot: tabRoot),
    body: body,
  );
}

/// The header of the four main tabs (canvas AppHeader) for the selected
/// branch: its name opens the branch picker, the bell opens its
/// notifications.
class ShellHeader extends StatelessWidget {
  const ShellHeader({required this.tabRoot, super.key});

  final String tabRoot;

  @override
  Widget build(BuildContext context) {
    final branches = context.watch<BranchCubit>().state;
    final unread = context.select<NotificationsCubit, int>(
      (c) => c.state.unreadFor(branches.selectedId),
    );
    return AppHeader(
      branchName: labelOf(context, branches),
      dateLabel: AppFormat.of(
        context,
      ).date(sl<Clock>().now(), withWeekday: true),
      unreadCount: unread,
      onBranchTap: () => _pickBranch(context),
      onNotificationsTap: () =>
          context.push('$tabRoot/${AppRoutes.notifications}'),
    );
  }

  /// "[clinic] – [branch]" for the selected branch, empty while loading.
  static String labelOf(BuildContext context, BranchState state) {
    final clinic = state.clinicName;
    final branch = state.selected;
    if (clinic == null || branch == null) return '';
    return branchLabel(clinic, branch, context.locale.languageCode);
  }

  Future<void> _pickBranch(BuildContext context) async {
    final notifications = context.read<NotificationsCubit>();
    final cubit = context.read<BranchCubit>();
    final choice = await showBranchPicker(
      context,
      unreadFor: notifications.state.unreadFor,
    );
    if (!context.mounted) return;
    switch (choice) {
      case PickedBranch(:final branch) when branch.id != cubit.state.selectedId:
        // The tab stays; its content follows the new branch.
        cubit.select(branch.id);
        AppToast.show(
          context,
          message: 'branch_switched'.tr(
            namedArgs: {'branch': labelOf(context, cubit.state)},
          ),
        );
      case AddBranch():
        await context.push(
          '$tabRoot/${AppRoutes.newBranch}?${AppRoutes.createQuery}=1',
        );
      case PickedBranch() || null:
        break;
    }
  }
}
