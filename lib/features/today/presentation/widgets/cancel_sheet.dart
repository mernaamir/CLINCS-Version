import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/appointment_actions.dart';
import 'package:urclinic_clinic_app/features/today/presentation/widgets/appointment_sheet.dart';

/// "Cancel appointment" (R17, canvas CancelSheet): what happens, a
/// required reason, then the red button. Only its buttons close it.
/// Resolves to `true` once cancelled.
Future<bool> showCancelSheet(
  BuildContext context,
  Appointment appointment,
) async {
  final actions = context.read<AppointmentActions>();
  final done = await showAppSheet<bool>(
    context: context,
    title: 'appt_cancel'.tr(),
    subtitle: 'cancel_when'.tr(
      namedArgs: {
        'name': appointment.patientName,
        'when': appointmentWhen(appointment, AppFormat.of(context)),
      },
    ),
    dismissible: false,
    builder: (_) => RepositoryProvider<AppointmentActions>.value(
      value: actions,
      child: CancelSheetBody(appointment: appointment),
    ),
  );
  return done ?? false;
}

/// The inside of the cancel sheet. Public for goldens.
class CancelSheetBody extends StatefulWidget {
  const CancelSheetBody({required this.appointment, super.key});

  final Appointment appointment;

  @override
  State<CancelSheetBody> createState() => _CancelSheetBodyState();
}

class _CancelSheetBodyState extends State<CancelSheetBody> {
  final _reason = TextEditingController();
  bool _missing = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        for (final line in [
          'cancel_reason_reaches'.tr(),
          'cancel_time_frees'.tr(),
          'cancel_kept_red'.tr(),
        ])
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 8),
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.muted,
                  ),
                ),
              ),
              Expanded(child: Text(line, style: texts.body)),
            ],
          ),
        AppTextField(
          label: 'cancel_reason_label'.tr(),
          controller: _reason,
          required: true,
          maxLines: 3,
          placeholder: 'cancel_reason_placeholder'.tr(),
          errorText: _missing ? 'cancel_reason_missing'.tr() : null,
          onChanged: (_) {
            if (_missing) setState(() => _missing = false);
          },
        ),
        AppButton(
          label: 'appt_cancel'.tr(),
          variant: AppButtonVariant.destructiveFilled,
          onPressed: _confirm,
        ),
        AppButton(
          label: 'cancel_back'.tr(),
          variant: AppButtonVariant.neutral,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }

  Future<void> _confirm() async {
    if (_reason.text.trim().isEmpty) {
      setState(() => _missing = true);
      return;
    }
    final failure = await context.read<AppointmentActions>().cancel(
      widget.appointment.id,
      _reason.text,
    );
    if (!mounted) return;
    if (failure != null) {
      AppToast.show(context, message: failure.localizedMessage);
      return;
    }
    Navigator.of(context).pop(true);
  }
}
