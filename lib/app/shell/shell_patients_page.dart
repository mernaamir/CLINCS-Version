import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/pages/patients_page.dart';

/// «المرضى» under the selected branch's name.
class ShellPatientsPage extends StatelessWidget {
  const ShellPatientsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final branches = context.watch<BranchCubit>();
    return PatientsPage(
      subtitle: ShellHeader.labelOf(context, branches.state),
      onRetry: branches.state.selectedId == null ? branches.load : null,
    );
  }
}
