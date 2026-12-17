import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/publish_bar.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/branches/domain/services/publish_check.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_state.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/widgets/branch_status.dart';

/// The selected branch's status bar, and the saved-changes bar under it
/// (canvas PublishBar on Today). Requests run here; pages that are not
/// built yet open through the callbacks.
class BranchStatusBar extends StatelessWidget {
  const BranchStatusBar({
    required this.onOpenClinicProfile,
    required this.onOpenNewBranch,
    required this.onOpenSettings,
    this.onIncomplete,
    super.key,
  });

  /// "Clinic profile" and "See the reason".
  final VoidCallback onOpenClinicProfile;

  /// "Continue" on a new branch.
  final VoidCallback onOpenNewBranch;

  /// "Settings" and "Details" on a delete request.
  final VoidCallback onOpenSettings;

  /// «حدّث وانشر» was refused for missing fields (R48, R62): field →
  /// codes. Without it the refusal is a toast.
  final ValueChanged<Map<String, List<String>>>? onIncomplete;

  /// ASSUMPTION(api): a 422 with this code names the missing fields
  /// (docs/api/profile.md).

  @override
  Widget build(BuildContext context) => BlocBuilder<BranchCubit, BranchState>(
    builder: (context, state) {
      final branch = state.selected;
      if (branch == null) return const SizedBox.shrink();
      final kind = statusBarKind(branch);
      final changes = showsChangesBar(branch);
      if (kind == null && !changes) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          AppSpacing.s16,
          AppSpacing.s16,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            if (kind != null)
              PublishBar(
                kind: kind,
                disabledReason: kind == BranchStatusKind.approved && state.busy
                    ? 'common_loading'.tr()
                    : null,
                daysLeft: AppFormat.of(
                  context,
                ).number(branch.restoreDaysLeft ?? 0),
                onAction: () => _act(context, kind),
              ),
            if (changes)
              PublishBar(
                kind: BranchStatusKind.changes,
                disabledReason: state.busy ? 'common_loading'.tr() : null,
                onAction: () => _act(context, BranchStatusKind.changes),
              ),
          ],
        ),
      );
    },
  );

  Future<void> _act(BuildContext context, BranchStatusKind kind) async {
    final cubit = context.read<BranchCubit>();
    Future<void> send(Future<Failure?> Function() request, String done) async {
      final failure = await request();
      if (!context.mounted) return;
      AppToast.show(context, message: failure?.localizedMessage ?? done);
    }

    switch (kind) {
      case BranchStatusKind.changes || BranchStatusKind.approved:
        if (cubit.state.busy) return;
        final branchId = cubit.state.selectedId;
        final failure = await cubit.publish();
        if (!context.mounted) return;
        if (failure is ValidationFailure &&
            failure.code == branchIncompleteCode &&
            onIncomplete != null) {
          onIncomplete!(failure.fieldCodes);
          return;
        }
        final updated = cubit.state.branches
            .where((branch) => branch.id == branchId)
            .firstOrNull;
        AppToast.show(
          context,
          message: failure == null
              ? submissionSuccessMessage(updated)
              : submissionFailureMessage(failure),
        );
      case BranchStatusKind.frozen || BranchStatusKind.unfreezeRejected:
        await send(cubit.requestUnfreeze, 'publish_unfreeze_sent'.tr());
      case BranchStatusKind.unfreezePending:
        await send(cubit.cancelUnfreeze, 'publish_unfreeze_cancelled'.tr());
      case BranchStatusKind.deleted || BranchStatusKind.restoreRejected:
        await send(cubit.requestRestore, 'publish_restore_sent'.tr());
      case BranchStatusKind.restorePending:
        await send(cubit.cancelRestore, 'publish_restore_cancelled'.tr());
      case BranchStatusKind.review || BranchStatusKind.rejected:
        onOpenClinicProfile();
      case BranchStatusKind.draft:
        onOpenNewBranch();
      case BranchStatusKind.deletePending || BranchStatusKind.deleteApproved:
        onOpenSettings();
    }
  }
}
