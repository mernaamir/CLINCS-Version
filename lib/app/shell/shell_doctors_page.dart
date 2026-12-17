import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/delete_doctor/cubit/delete_doctor_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/pages/doctor_form_args.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/pages/doctor_form_page.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/pages/doctors_page.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/pages/times_page.dart';

/// «التخصصات والأطباء» under the selected branch's name. «ملف الطبيب»
/// opens in the current flow, either More or the new-branch steps.
class ShellDoctorsPage extends StatelessWidget {
  const ShellDoctorsPage({
    this.formPath = _defaultFormPath,
    this.returnAfterAdding = false,
    super.key,
  });

  static const _defaultFormPath =
      '${AppRoutes.more}/${AppRoutes.doctors}/${AppRoutes.doctorForm}';

  final String formPath;
  final bool returnAfterAdding;

  @override
  Widget build(BuildContext context) => DoctorsPage(
    subtitle: ShellHeader.labelOf(context, context.watch<BranchCubit>().state),
    openForm: (args) => context.push<DoctorProfile>(formPath, extra: args),
    onDoctorAdded: returnAfterAdding
        ? () {
            if (ModalRoute.isCurrentOf(context) == true) {
              Navigator.of(context).pop();
            }
          }
        : null,
    deleteCubit: () => sl<DeleteDoctorCubit>(),
  );
}

/// «ملف الطبيب» with its own cubit, for a new or an existing doctor.
class ShellDoctorFormPage extends StatelessWidget {
  const ShellDoctorFormPage({required this.args, super.key});

  final DoctorFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final repository = sl<CatalogueRepository>();
      final doctor = args.doctor;
      return (doctor == null
            ? DoctorFormCubit.create(
                repository,
                branchId: args.branchId,
                catalogue: args.catalogue,
                specialityId: args.specialityId!,
              )
            : DoctorFormCubit.edit(
                repository,
                branchId: args.branchId,
                catalogue: args.catalogue,
                doctor: doctor,
              ))
        ..load();
    },
    child: DoctorFormPage(savedName: args.doctor?.name),
  );
}

/// «أوقات المواعيد» under the selected branch's name.
class ShellTimesPage extends StatelessWidget {
  const ShellTimesPage({super.key});

  @override
  Widget build(BuildContext context) => TimesPage(
    subtitle: ShellHeader.labelOf(context, context.watch<BranchCubit>().state),
  );
}
