import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/widgets/branch_status_bar.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/pages/profile_page.dart';

/// The selected branch's status bar inside the tab at [root]. A publish
/// refused for missing fields opens «ملف العيادة» with the list (R62).
class ShellStatusBar extends StatelessWidget {
  const ShellStatusBar({required this.root, this.onProfile = false, super.key});

  final String root;

  /// Already on «ملف العيادة»: the list shows here, nothing opens.
  final bool onProfile;

  @override
  Widget build(BuildContext context) {
    void push(String page) => context.push('$root/$page');
    return BranchStatusBar(
      onOpenClinicProfile: () {
        if (!onProfile) push(AppRoutes.clinicProfile);
      },
      onOpenNewBranch: () => push(AppRoutes.newBranch),
      onOpenSettings: () => push(AppRoutes.settings),
      onIncomplete: (fieldCodes) {
        context.read<ProfileCubit>().showMissing(fieldCodes);
        if (!onProfile) push(AppRoutes.clinicProfile);
      },
    );
  }
}

/// «ملف العيادة» under the selected branch's name, inside the tab at
/// [root].
class ShellProfilePage extends StatelessWidget {
  const ShellProfilePage({required this.root, super.key});

  final String root;

  @override
  Widget build(BuildContext context) => ProfilePage(
    subtitle: ShellHeader.labelOf(context, context.watch<BranchCubit>().state),
    top: ShellStatusBar(root: root, onProfile: true),
    onOpenDoctors: () => context.go('${AppRoutes.more}/${AppRoutes.doctors}'),
  );
}
