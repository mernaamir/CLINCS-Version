import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_cubit.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_state.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_parts.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_sheets.dart';

/// «الأوقات المسكّرة»: the day's closed starts. Each one opens the same
/// sheet as in Schedule, with «فتح الوقت» (R70).
// ASSUMPTION(design): the canvas draws the link «الأوقات المسكّرة (n)»
// but not what it opens (STATUS D-039).
Future<void> showClosedTimes(BuildContext context) {
  final cubit = context.read<AllAppointmentsCubit>();
  return showAppSheet<void>(
    context: context,
    title: 'all_closed_title'.tr(),
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const ClosedTimesBody()),
  );
}

/// Public for goldens.
class ClosedTimesBody extends StatelessWidget {
  const ClosedTimesBody({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AllAppointmentsCubit, AllAppointmentsState>(
        builder: (context, state) {
          final format = AppFormat.of(context);
          final colors = context.colors;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final time in state.closed)
                Semantics(
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    onTap: () => _open(context, time),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSizes.minTapTarget + 8,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s8,
                          vertical: AppSpacing.s6,
                        ),
                        child: Row(
                          spacing: AppSpacing.s12,
                          children: [
                            Icon(AppIcons.time, size: 20, color: colors.muted),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    format.time(time.at),
                                    style: context.texts.bodyLarge.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    doctorTitle(context, time.doctor),
                                    style: context.texts.caption.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              AppIcons.forward,
                              size: 20,
                              color: colors.iconSoft,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      );

  Future<void> _open(BuildContext context, ClosedTime time) async {
    final cubit = context.read<AllAppointmentsCubit>();
    final opened = await showClosedSlot(
      context,
      at: time.at,
      doctor: time.doctor,
      onOpen: () async {
        final failure = await cubit.openClosed(time);
        if (failure != null && context.mounted) {
          AppToast.show(context, message: failure.localizedMessage);
        }
        return failure == null;
      },
    );
    if (!opened || !context.mounted) return;
    AppToast.show(context, message: 'appt_slot_opened'.tr());
    // The last closed time is open: nothing is left to list.
    if (cubit.state.closed.isEmpty) Navigator.of(context).pop();
  }
}
