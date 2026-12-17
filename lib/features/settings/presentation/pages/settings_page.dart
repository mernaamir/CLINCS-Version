import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_state.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/widgets/settings_account_section.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/widgets/settings_branch_requests.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/widgets/settings_password_section.dart';

/// Clinic account settings and requests for the selected branch.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.subtitle,
    required this.top,
    required this.email,
    required this.onSignOut,
    super.key,
  });

  final String subtitle;
  final Widget top;
  final String email;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(title: 'shell_settings'.tr(), subtitle: subtitle),
    body: BlocBuilder<BranchCubit, BranchState>(
      builder: (context, state) => Column(
        children: [
          top,
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 24),
              children: [
                SettingsAccountSection(email: email),
                const SizedBox(height: AppSpacing.cardGap),
                const SettingsPasswordSection(),
                ...SettingsBranchRequests.sections(context, state),
                const SizedBox(height: AppSpacing.s14),
                AppButton(
                  label: 'more_sign_out'.tr(),
                  variant: AppButtonVariant.destructive,
                  onPressed: onSignOut,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
