import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/delete_doctor/cubit/delete_doctor_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';

/// «حذف د. …» (canvas DeleteDoctor, R40, CM-DOC-05): the upcoming patients
/// first, each cancelled alone or all at once with a reason that is
/// required; «حذف الطبيب» works once the list is empty. With no booking
/// it is a simple confirmation. Resolves to `true` once deleted.
Future<bool> showDeleteDoctorSheet(
  BuildContext context, {
  required DeleteDoctorCubit cubit,
  required DoctorProfile doctor,
}) async {
  final deleted = await showAppSheet<bool>(
    context: context,
    title: 'doctors_delete_title'.tr(
      namedArgs: {'name': localName(context, doctor.name)},
    ),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: DeleteDoctorBody(doctor: doctor),
    ),
  );
  return deleted ?? false;
}

/// The inside of [showDeleteDoctorSheet]. Public for the goldens.
class DeleteDoctorBody extends StatefulWidget {
  const DeleteDoctorBody({required this.doctor, super.key});

  final DoctorProfile doctor;

  @override
  State<DeleteDoctorBody> createState() => _DeleteDoctorBodyState();
}

class _DeleteDoctorBodyState extends State<DeleteDoctorBody> {
  final _reason = TextEditingController();
  bool _checked = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _reasonMissing => _reason.text.trim().isEmpty;

  Future<void> _cancel(
    Future<Failure?> Function(String reason) run,
    String done,
  ) async {
    if (_reasonMissing) {
      setState(() => _checked = true);
      return;
    }
    final failure = await run(_reason.text);
    if (!mounted) return;
    AppToast.show(context, message: failure?.localizedMessage ?? done);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<DeleteDoctorCubit, DeleteDoctorState>(
        builder: (context, state) => switch (state.status) {
          LoadStatus.loading => const SkeletonList(rows: 2),
          LoadStatus.failure => EmptyState(
            icon: AppIcons.alert,
            title: state.failure.messageOrUnknown,
            actionLabel: 'common_retry'.tr(),
            onAction: () => context.read<DeleteDoctorCubit>().retry(),
          ),
          LoadStatus.ready => _ready(context, state),
        },
      );

  Widget _ready(BuildContext context, DeleteDoctorState state) {
    final cubit = context.read<DeleteDoctorCubit>();
    final format = AppFormat.of(context);
    final texts = context.texts;
    final colors = context.colors;
    final n = state.upcoming.length;
    final female = widget.doctor.gender == Gender.female;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        if (n == 0)
          Text('doctors_delete_no_bookings'.tr(), style: texts.body)
        else ...[
          Text(
            female
                ? 'doctors_delete_has_female'.plural(
                    n,
                    args: [format.number(n)],
                  )
                : 'doctors_delete_has'.plural(n, args: [format.number(n)]),
            style: texts.body.copyWith(color: colors.inkSoft),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: colors.line),
            ),
            child: Column(
              children: [
                for (var i = 0; i < n; i++)
                  _BookingRow(
                    appointment: state.upcoming[i],
                    first: i == 0,
                    busy: state.busy,
                    onCancel: () => _cancel(
                      (r) => cubit.cancel(state.upcoming[i], r),
                      'doctors_toast_cancelled'.tr(
                        namedArgs: {'name': state.upcoming[i].patientName},
                      ),
                    ),
                  ),
              ],
            ),
          ),
          AppTextField(
            label: 'cancel_reason_label'.tr(),
            controller: _reason,
            required: true,
            maxLines: 3,
            hint: 'doctors_reason_hint'.tr(),
            errorText: _checked && _reasonMissing
                ? 'doctors_reason_missing'.tr()
                : null,
            onChanged: (_) => setState(() {}),
          ),
          AppButton(
            label: 'doctors_cancel_all'.tr(
              namedArgs: {'count': format.number(n)},
            ),
            variant: AppButtonVariant.destructiveSoft,
            size: AppButtonSize.medium,
            onPressed: state.busy
                ? () {}
                : () => _cancel(
                    cubit.cancelAll,
                    'doctors_toast_cancelled_all'.plural(
                      n,
                      args: [format.number(n)],
                    ),
                  ),
          ),
        ],
        Divider(color: colors.neutralSoft, height: 1),
        AppButton(
          label: 'doctors_delete_button'.tr(),
          variant: AppButtonVariant.destructiveFilled,
          disabledReason: state.canDelete ? null : 'doctors_delete_wait'.tr(),
          showDisabledReason: false,
          onPressed: () async {
            if (state.busy) return;
            final failure = await cubit.delete();
            if (!context.mounted) return;
            if (failure == null) {
              Navigator.of(context).pop(true);
            } else {
              AppToast.show(context, message: failure.localizedMessage);
            }
          },
        ),
        Text(
          'doctors_delete_note'.tr(),
          style: texts.micro,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _BookingRow extends StatelessWidget {
  const _BookingRow({
    required this.appointment,
    required this.first,
    required this.busy,
    required this.onCancel,
  });

  final Appointment appointment;
  final bool first;
  final bool busy;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final texts = context.texts;
    final colors = context.colors;
    final phone = appointment.phone;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: first
            ? null
            : Border(top: BorderSide(color: colors.neutralSoft)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 4, 10),
        child: Row(
          spacing: AppSpacing.s10,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appointment.patientName,
                    style: texts.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'doctors_delete_when'.tr(
                      namedArgs: {
                        'date': format.date(appointment.at, withWeekday: true),
                        'time': format.time(appointment.at),
                      },
                    ),
                    style: texts.caption,
                  ),
                  if (phone != null)
                    Text(format.phone(phone), style: texts.caption),
                ],
              ),
            ),
            TextButton(
              onPressed: busy ? null : onCancel,
              style: TextButton.styleFrom(
                foregroundColor: colors.danger,
                textStyle: texts.caption.copyWith(fontWeight: FontWeight.w600),
              ),
              child: Semantics(
                label: 'doctors_cancel_one_label'.tr(
                  namedArgs: {'name': appointment.patientName},
                ),
                excludeSemantics: true,
                child: Text('doctors_cancel_one'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
