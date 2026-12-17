import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_state.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/widgets/branch_status.dart';

/// What the user picked in the branch sheet.
sealed class BranchPickerChoice {
  const BranchPickerChoice();
}

final class PickedBranch extends BranchPickerChoice {
  const PickedBranch(this.branch);

  final Branch branch;
}

final class AddBranch extends BranchPickerChoice {
  const AddBranch();
}

/// Opens "Branch" (canvas BranchPicker): every branch with its state, the
/// chosen one ticked, deleted ones last, and "Add a new branch" at the end.
Future<BranchPickerChoice?> showBranchPicker(
  BuildContext context, {
  required int Function(String branchId) unreadFor,
}) => showAppSheet<BranchPickerChoice>(
  context: context,
  title: 'branch_picker_title'.tr(),
  subtitle: 'branch_picker_subtitle'.tr(),
  builder: (_) => BlocProvider.value(
    value: context.read<BranchCubit>(),
    child: BranchPickerList(unreadFor: unreadFor),
  ),
);

/// The inside of the branch sheet. Public for the component gallery and
/// goldens.
class BranchPickerList extends StatelessWidget {
  const BranchPickerList({required this.unreadFor, super.key});

  final int Function(String branchId) unreadFor;

  @override
  Widget build(BuildContext context) => BlocBuilder<BranchCubit, BranchState>(
    builder: (context, state) {
      final format = AppFormat.of(context);
      final code = context.locale.languageCode;
      final clinic = state.clinicName;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (clinic != null)
            for (final branch in state.branches)
              _BranchRow(
                label: branchLabel(clinic, branch, code),
                status: branchStatusLine(branch, unreadFor(branch.id), format),
                selected: branch.id == state.selectedId,
                muted: branch.isDeleted,
                onTap: () => Navigator.of(context).pop(PickedBranch(branch)),
              ),
          _AddBranchRow(
            onTap: () => Navigator.of(context).pop(const AddBranch()),
          ),
        ],
      );
    },
  );
}

class _BranchRow extends StatelessWidget {
  const _BranchRow({
    required this.label,
    required this.status,
    required this.selected,
    required this.muted,
    required this.onTap,
  });

  final String label;
  final String status;
  final bool selected;

  /// Deleted branches read quieter (canvas).
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final primary = context.scheme.primary;
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s10,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.primarySoft : null,
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              _Radio(selected: selected),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s2,
                  children: [
                    Text(
                      label,
                      style: texts.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: muted
                            ? colors.muted
                            : selected
                            ? primary
                            : colors.ink,
                      ),
                    ),
                    Text(
                      status,
                      style: texts.caption.copyWith(color: colors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final primary = context.scheme.primary;
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? primary : context.colors.controlLine,
          width: 2,
        ),
      ),
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, color: primary),
            )
          : null,
    );
  }
}

class _AddBranchRow extends StatelessWidget {
  const _AddBranchRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = context.scheme.primary;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s10,
          ),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              Icon(AppIcons.add, size: 20, color: primary),
              Expanded(
                child: Text(
                  'branch_add'.tr(),
                  style: context.texts.body.copyWith(
                    color: primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
