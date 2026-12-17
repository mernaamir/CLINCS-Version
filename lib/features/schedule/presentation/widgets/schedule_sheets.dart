import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/month_calendar.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_parts.dart';

/// «اختار الطبيب» (canvas DoctorPicker, R67): search in either language,
/// each doctor once with their specialities. Resolves to the doctor's id.
Future<String?> showDoctorPicker(
  BuildContext context, {
  required List<Doctor> doctors,
  required String? selectedId,
}) => showAppSheet<String>(
  context: context,
  title: 'doctor_picker_title'.tr(),
  builder: (_) => DoctorPickerBody(doctors: doctors, selectedId: selectedId),
);

/// Public for goldens.
class DoctorPickerBody extends StatefulWidget {
  const DoctorPickerBody({
    required this.doctors,
    required this.selectedId,
    this.initialQuery = '',
    super.key,
  });

  final List<Doctor> doctors;
  final String? selectedId;
  final String initialQuery;

  @override
  State<DoctorPickerBody> createState() => _DoctorPickerBodyState();
}

class _DoctorPickerBodyState extends State<DoctorPickerBody> {
  late final _query = TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final found = [
      for (final d in widget.doctors)
        if (d.matches(_query.text)) d,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Semantics(
          textField: true,
          label: 'doctor_picker_search'.tr(),
          child: TextField(
            controller: _query,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            style: context.texts.bodyLarge,
            decoration: InputDecoration(
              isDense: true,
              hintText: 'doctor_picker_placeholder'.tr(),
              prefixIcon: Icon(AppIcons.search, size: 18, color: colors.muted),
              filled: true,
              fillColor: colors.neutralSoft,
              constraints: const BoxConstraints(minHeight: AppSizes.field),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.control),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        // CM-SCHED-06: no match differs from no doctors at all.
        if (widget.doctors.isEmpty || found.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
            child: Text(
              widget.doctors.isEmpty
                  ? 'sched_no_doctors'.tr()
                  : 'doctor_picker_no_match'.tr(),
              textAlign: TextAlign.center,
              style: context.texts.body.copyWith(color: colors.muted),
            ),
          )
        else
          Semantics(
            container: true,
            label: 'doctor_picker_list'.tr(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s6,
              children: [
                for (final d in found)
                  _DoctorOption(doctor: d, selected: d.id == widget.selectedId),
              ],
            ),
          ),
        Text('doctor_picker_note'.tr(), style: context.texts.caption),
      ],
    );
  }
}

class _DoctorOption extends StatelessWidget {
  const _DoctorOption({required this.doctor, required this.selected});

  final Doctor doctor;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: AppFormat.of(context).list([
        doctorTitle(context, doctor),
        doctorSpecialities(context, doctor),
      ]),
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.control),
          onTap: () => Navigator.of(context).pop(doctor.id),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s10),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                DoctorAvatar(doctor: doctor),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctorTitle(context, doctor),
                        style: context.texts.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        doctorSpecialities(context, doctor),
                        style: context.texts.caption,
                      ),
                    ],
                  ),
                ),
                if (selected) Icon(AppIcons.done, size: 20, color: colors.navy),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «اختار التاريخ» (canvas DatePicker, R66): today to day 90, the app's
/// own calendar. Choosing a day closes it.
Future<DateTime?> showSchedulePicker(
  BuildContext context, {
  required DateTime today,
  required DateTime? selected,
  required int maxDays,
}) {
  final last = DateTime(today.year, today.month, today.day + maxDays - 1);
  final format = AppFormat.of(context);
  return showAppSheet<DateTime>(
    context: context,
    title: 'date_picker_title'.tr(),
    subtitle: 'date_picker_range'.tr(
      namedArgs: {'date': format.date(last), 'days': format.number(maxDays)},
    ),
    builder: (context) => MonthCalendar(
      first: today,
      last: last,
      today: today,
      selected: selected,
      onSelected: (d) => Navigator.of(context).pop(d),
    ),
  );
}

/// The date, time and doctor at the top of a start's sheet.
class SlotWhenCard extends StatelessWidget {
  const SlotWhenCard({required this.at, required this.doctor, super.key});

  final DateTime at;
  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final format = AppFormat.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s12,
        children: [
          Icon(AppIcons.date, size: 20, color: colors.navy),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s2,
              children: [
                Text(
                  'appt_when'.tr(
                    namedArgs: {
                      'date': format.date(at, withWeekday: true),
                      'time': format.time(at),
                    },
                  ),
                  style: context.texts.body.copyWith(
                    color: colors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  doctorTitle(context, doctor),
                  style: context.texts.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// «وقت مسكّر» (canvas ClosedSlot, R70). Resolves to `true` when the
/// clinic opens it.
Future<bool> showClosedSlot(
  BuildContext context, {
  required DateTime at,
  required Doctor doctor,
  required Future<bool> Function() onOpen,
}) async {
  final opened = await showAppSheet<bool>(
    context: context,
    title: 'closed_title'.tr(),
    builder: (_) => ClosedSlotBody(at: at, doctor: doctor, onOpen: onOpen),
  );
  return opened ?? false;
}

/// Public for goldens.
class ClosedSlotBody extends StatefulWidget {
  const ClosedSlotBody({
    required this.at,
    required this.doctor,
    required this.onOpen,
    super.key,
  });

  final DateTime at;
  final Doctor doctor;
  final Future<bool> Function() onOpen;

  @override
  State<ClosedSlotBody> createState() => _ClosedSlotBodyState();
}

class _ClosedSlotBodyState extends State<ClosedSlotBody> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    final done = await widget.onOpen();
    if (!mounted) return;
    setState(() => _opening = false);
    if (done) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.s14,
    children: [
      SlotWhenCard(at: widget.at, doctor: widget.doctor),
      Text(
        'closed_note'.tr(),
        style: context.texts.body.copyWith(color: context.colors.muted),
      ),
      AppButton(
        label: 'appt_open_slot'.tr(),
        size: AppButtonSize.medium,
        disabledReason: _opening ? 'common_loading'.tr() : null,
        onPressed: _open,
      ),
    ],
  );
}

/// What the clinic chose when the start was booked first elsewhere.
enum SlotTakenChoice { pickOther, cancel }

/// «هالوقت انحجز قبل شوي» (canvas SlotTaken, R69): the phone booking was
/// not saved; the caller's details wait for another time.
Future<SlotTakenChoice> showSlotTaken(
  BuildContext context, {
  required DateTime at,
  required Doctor doctor,
}) async {
  final choice = await showDialog<SlotTakenChoice>(
    context: context,
    barrierDismissible: false,
    barrierColor: context.colors.overlay,
    builder: (_) => SlotTakenDialog(at: at, doctor: doctor),
  );
  return choice ?? SlotTakenChoice.cancel;
}

/// Public for goldens.
class SlotTakenDialog extends StatelessWidget {
  const SlotTakenDialog({required this.at, required this.doctor, super.key});

  final DateTime at;
  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final format = AppFormat.of(context);
    return Dialog(
      backgroundColor: context.scheme.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sheet),
      ),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: 'taken_title'.tr(),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 22, 20, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s10,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.warningSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(AppIcons.time, size: 22, color: colors.warning),
                ),
              ),
              Semantics(
                header: true,
                child: Text(
                  'taken_title'.tr(),
                  style: context.texts.title.copyWith(color: colors.ink),
                ),
              ),
              Text(
                'taken_body'.tr(
                  namedArgs: {
                    'time': format.time(at),
                    'doctor': doctorTitle(context, doctor),
                  },
                ),
                style: context.texts.body.copyWith(color: colors.muted),
              ),
              const SizedBox(height: AppSpacing.s6),
              AppButton(
                label: 'taken_pick_other'.tr(),
                size: AppButtonSize.medium,
                onPressed: () =>
                    Navigator.of(context).pop(SlotTakenChoice.pickOther),
              ),
              AppButton(
                label: 'taken_cancel'.tr(),
                variant: AppButtonVariant.tertiary,
                size: AppButtonSize.medium,
                onPressed: () =>
                    Navigator.of(context).pop(SlotTakenChoice.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
