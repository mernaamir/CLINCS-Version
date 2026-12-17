import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/pages/all_appointments_page.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';

/// «كل المواعيد» under the selected branch's name.
class ShellAllAppointmentsPage extends StatelessWidget {
  const ShellAllAppointmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final branches = context.watch<BranchCubit>();
    return AllAppointmentsPage(
      subtitle: ShellHeader.labelOf(context, branches.state),
      onRetry: branches.state.selectedId == null ? branches.load : null,
    );
  }
}
