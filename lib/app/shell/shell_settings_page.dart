import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/app/shell/shell_profile_page.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/pages/settings_page.dart';

/// «الإعدادات» under the selected branch's name, inside the tab at
/// [root]. The status bar shows on top, as the canvas does when the
/// delete request is approved.
class ShellSettingsPage extends StatelessWidget {
  const ShellSettingsPage({required this.root, super.key});

  final String root;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>();
    return BlocProvider(
      create: (_) {
        unawaited(session.loadAccount());
        return sl<SettingsCubit>();
      },
      child: BlocListener<SettingsCubit, SettingsState>(
        listenWhen: (previous, current) =>
            previous.updatedAccount != current.updatedAccount,
        listener: (context, state) {
          if (state.updatedAccount case final account?) {
            session.updateAccount(account);
          }
        },
        child: SettingsPage(
          subtitle: ShellHeader.labelOf(
            context,
            context.watch<BranchCubit>().state,
          ),
          top: ShellStatusBar(root: root),
          email: session.state.account?.email ?? '',
          onSignOut: session.signOut,
        ),
      ),
    );
  }
}
