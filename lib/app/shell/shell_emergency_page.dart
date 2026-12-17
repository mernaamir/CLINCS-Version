import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_profile_page.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/emergency/presentation/pages/emergency_page.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

/// Emergency for the selected branch. Today's requests come from Today,
/// which also counts them on the tab, so both stay in step; the switch
/// belongs to the branch and is published with it (R57). The status bar
/// carries «حدّث وانشر» (canvas Emergency, KB R62).
class ShellEmergencyPage extends StatelessWidget {
  const ShellEmergencyPage({super.key});

  static const _root = AppRoutes.emergency;

  @override
  Widget build(BuildContext context) {
    final today = context.watch<TodayCubit>();
    final branch = context.select<BranchCubit, EmergencyService>((c) {
      final b = c.state.selected;
      return (on: b?.emergencyOn ?? false, live: b?.emergencyLive ?? false);
    });
    final state = today.state;
    return EmergencyPage(
      top: const ShellStatusBar(root: _root),
      status: state.status,
      failure: state.failure,
      requests: state.emergencies,
      service: branch,
      onToggle: context.read<BranchCubit>().setEmergency,
      onMark: today.setEmergency,
      onRetry: today.retry,
    );
  }
}
