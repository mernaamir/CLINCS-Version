import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/more/presentation/pages/more_page.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

/// «المزيد»: each row opens its page inside this tab, so the tab bar stays
/// (KB R72). The badge on «الحضور» is Today's count.
class ShellMorePage extends StatelessWidget {
  const ShellMorePage({super.key});

  static const _root = AppRoutes.more;

  @override
  Widget build(BuildContext context) {
    final clock = sl<Clock>();
    final signingOut = context.select<SessionCubit, bool>(
      (session) => session.state.isSigningOut,
    );
    final count = context.select<TodayCubit, int>(
      (c) => c.state.needingAttendance(clock.now()).length,
    );
    return MorePage(
      attendanceCount: count,
      onOpen: (destination) => context.push(
        '$_root/${switch (destination) {
          MoreDestination.attendance => AppRoutes.attendance,
          MoreDestination.patients => AppRoutes.patients,
          MoreDestination.allAppointments => AppRoutes.allAppointments,
          MoreDestination.doctors => AppRoutes.doctors,
          MoreDestination.times => AppRoutes.times,
          MoreDestination.clinicProfile => AppRoutes.clinicProfile,
          MoreDestination.offers => AppRoutes.offers,
          MoreDestination.settings => AppRoutes.settings,
        }}',
      ),
      onSignOut: signingOut
          ? null
          : () => context.read<SessionCubit>().signOut(),
    );
  }
}
