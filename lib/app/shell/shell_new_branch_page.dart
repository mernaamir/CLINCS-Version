import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_state.dart';
import 'package:urclinic_clinic_app/features/new_branch/presentation/cubit/new_branch_cubit.dart';
import 'package:urclinic_clinic_app/features/new_branch/presentation/pages/new_branch_page.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_state.dart';

/// «فرع جديد» inside the tab at [root]. With [creating] the form starts
/// empty and the branch is made by «حفظ الفرع» (the picker's «إضافة فرع»);
/// without it the page continues the selected new branch («إكمال» on its
/// bar).
class ShellNewBranchPage extends StatelessWidget {
  const ShellNewBranchPage({
    required this.root,
    this.creating = false,
    super.key,
  });

  final String root;
  final bool creating;

  static void _refreshSteps(BuildContext context, String? branchId) {
    if (branchId == null ||
        context.read<ProfileCubit>().state.branchId != branchId) {
      return;
    }
    context.read<NewBranchCubit>().load(branchId);
  }

  @override
  Widget build(BuildContext context) {
    final branches = context.read<BranchCubit>().state;
    final selected = branches.selectedId;
    return MultiBlocProvider(
      providers: [
        // The form is this page's own: the clinic profile's stays as it is.
        BlocProvider(
          create: (_) {
            final cubit = ProfileCubit(sl(), sl());
            if (creating || selected == null) {
              cubit.startNew();
            } else {
              cubit.load(selected, requireHours: false);
            }
            return cubit;
          },
        ),
        BlocProvider(
          create: (_) {
            final cubit = sl<NewBranchCubit>();
            if (!creating && selected != null) cubit.load(selected);
            return cubit;
          },
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<DoctorsCubit, DoctorsState>(
            bloc: sl<DoctorsCubit>(),
            listenWhen: (before, now) => before.revision != now.revision,
            listener: (context, state) =>
                _refreshSteps(context, state.branchId),
          ),
          BlocListener<TimesCubit, TimesState>(
            bloc: sl<TimesCubit>(),
            listenWhen: (before, now) => before.revision != now.revision,
            listener: (context, state) =>
                _refreshSteps(context, state.branchId),
          ),
        ],
        child: BlocBuilder<ProfileCubit, ProfileState>(
          buildWhen: (a, b) => a.branchId != b.branchId,
          builder: (context, profile) {
            final branches = context.watch<BranchCubit>();
            final state = branches.state;
            void open(String path) {
              if (profile.branchId case final id?) branches.select(id);
              context.push<void>(path);
            }

            return NewBranchPage(
              // Before the branch exists the header names the clinic only.
              subtitle: profile.branchId == null
                  ? state.clinicName?.of(context.locale.languageCode) ?? ''
                  : ShellHeader.labelOf(
                      context,
                      state.copyWith(selectedId: profile.branchId),
                    ),
              top: const SizedBox.shrink(),
              onOpenProfile: () => open('$root/${AppRoutes.clinicProfile}'),
              onOpenDoctors: () =>
                  open('$root/${AppRoutes.newBranch}/${AppRoutes.doctors}'),
              onOpenTimes: () =>
                  open('$root/${AppRoutes.newBranch}/${AppRoutes.times}'),
              onSent: () => context.canPop() ? context.pop() : null,
            );
          },
        ),
      ),
    );
  }
}
