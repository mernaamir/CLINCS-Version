import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/core/connectivity/connectivity_cubit.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_tab_bar.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/offline_bar.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/widgets/push_permission_sheet.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

/// The frame around the four main screens: the tab bar with the selected
/// branch's counts (R63). Each tab page draws the shared header itself
/// (`ShellPage`), so pages it opens can draw their own.
///
/// The first time the shell shows after sign-in, it asks about alerts
/// (canvas NotifPermission).
///
/// While the phone is offline a thin bar sits above the tab bar (plan §8).
class TabShell extends StatefulWidget {
  const TabShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<TabShell> {
  late final ConnectivityCubit _connectivity = sl<ConnectivityCubit>();

  @override
  void dispose() {
    unawaited(_connectivity.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<NotificationsCubit, NotificationsState>(
        listenWhen: (before, now) =>
            before.status != LoadStatus.ready &&
            now.status == LoadStatus.ready &&
            now.permission == PushPermission.notAsked,
        listener: (context, _) => askForPushPermission(context),
        child: Scaffold(
          body: widget.navigationShell,
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlocBuilder<ConnectivityCubit, bool>(
                bloc: _connectivity,
                builder: (context, online) =>
                    online ? const SizedBox.shrink() : const OfflineBar(),
              ),
              _TabBar(navigationShell: widget.navigationShell),
            ],
          ),
        ),
      );
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    // Today: appointments still to mark; Emergency: new requests (R63).
    final clock = sl<Clock>();
    final counts = context.select<TodayCubit, (int, int)>(
      (c) => (
        c.state.needingAttendance(clock.now()).length,
        c.state.newEmergencies.length,
      ),
    );
    return AppTabBar(
      semanticLabel: 'shell_nav_label'.tr(),
      currentIndex: navigationShell.currentIndex,
      onSelect: (index) => navigationShell.goBranch(
        index,
        // Tapping the active tab returns it to its first page.
        initialLocation: index == navigationShell.currentIndex,
      ),
      items: [
        AppTabItem(
          label: 'shell_tab_today'.tr(),
          icon: AppIcons.tabToday,
          count: counts.$1,
        ),
        AppTabItem(
          label: 'shell_tab_schedule'.tr(),
          icon: AppIcons.tabSchedule,
        ),
        AppTabItem(
          label: 'shell_tab_emergency'.tr(),
          icon: AppIcons.tabEmergency,
          count: counts.$2,
        ),
        AppTabItem(label: 'shell_tab_more'.tr(), icon: AppIcons.tabMore),
      ],
    );
  }
}
