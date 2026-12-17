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
import 'package:urclinic_clinic_app/core/text/bidi_isolate.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/widgets/all_appointments_parts.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_state.dart';

/// «من – إلى» for a leave (canvas Times): the month once when both dates
/// share it, «الأحد ٨ – الخميس ١٢ نوفمبر».
String leaveRange(BuildContext context, DateTime from, DateTime to) {
  final format = AppFormat.of(context);
  final sameYear = from.year == to.year;
  final start = sameYear && from.month == to.month
      ? '${format.weekday(from)} ${format.number(from.day)}'
      : format.date(from, withWeekday: true, withYear: !sameYear);
  return 'times_leave_range'.tr(
    namedArgs: {
      'from': start,
      'to': format.date(to, withWeekday: true, withYear: !sameYear),
    },
  );
}

/// «إضافة إجازة» (canvas LeaveSheet) for [doctor], or, with [saved], the
/// bookings on a saved leave («مواعيد بأيام الإجازة»). Resolves to true
/// once a leave is added.
Future<bool> showLeaveSheet(
  BuildContext context, {
  required DoctorProfile doctor,
  Leave? saved,
}) async {
  final name = localName(context, doctor.name);
  final added = await showAppSheet<bool>(
    context: context,
    title: saved == null
        ? 'times_leave_title'.tr()
        : 'times_leave_saved_title'.tr(),
    subtitle: saved == null
        ? 'times_leave_sub'.tr(namedArgs: {'name': name})
        : 'times_leave_saved_sub'.tr(
            namedArgs: {
              'name': name,
              'range': leaveRange(context, saved.from, saved.to),
            },
          ),
    builder: (_) => BlocProvider.value(
      value: context.read<TimesCubit>(),
      child: LeaveSheetBody(doctor: doctor, saved: saved),
    ),
  );
  return added ?? false;
}

/// The inside of [showLeaveSheet]. Public for the goldens.
class LeaveSheetBody extends StatefulWidget {
  const LeaveSheetBody({required this.doctor, this.saved, super.key});

  final DoctorProfile doctor;
  final Leave? saved;

  @override
  State<LeaveSheetBody> createState() => _LeaveSheetBodyState();
}

class _LeaveSheetBodyState extends State<LeaveSheetBody> {
  late DateTime? _from = widget.saved?.from;
  late DateTime? _to = widget.saved?.to;
  final _reason = TextEditingController();
  bool _datesChecked = false;
  bool _reasonStep = false;
  bool _reasonChecked = false;
  bool _busy = false;

  bool get _adding => widget.saved == null;
  bool get _reasonMissing => _reason.text.trim().isEmpty;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _pickFrom(TimesCubit cubit) async {
    final picked = await showDayPicker(
      context,
      first: cubit.today,
      last: cubit.lastDate,
      today: cubit.today,
      selected: _from,
    );
    if (picked == null) return;
    setState(() {
      _from = picked;
      // «إلى» never comes before «من».
      if (_to == null || _to!.isBefore(picked)) _to = picked;
    });
  }

  Future<void> _pickTo(TimesCubit cubit) async {
    final picked = await showDayPicker(
      context,
      first: _from ?? cubit.today,
      last: cubit.lastDate,
      today: cubit.today,
      selected: _to,
    );
    if (picked != null) setState(() => _to = picked);
  }

  /// The alert updating is the confirmation (canvas LeaveSheet): a toast
  /// would cover «+ إضافة إجازة». Only a failure is shown.
  Future<void> _confirmCancel(TimesCubit cubit) async {
    if (_reasonMissing) {
      setState(() => _reasonChecked = true);
      return;
    }
    setState(() => _busy = true);
    final failure = await cubit.cancelBookingsIn(_from!, _to!, _reason.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _reasonStep = false;
    });
    if (failure != null) {
      AppToast.show(context, message: failure.localizedMessage);
    }
  }

  Future<void> _add(TimesCubit cubit) async {
    if (_from == null || _to == null) {
      setState(() => _datesChecked = true);
      return;
    }
    final added = 'times_leave_added'.tr();
    setState(() => _busy = true);
    final failure = await cubit.addLeave(_from!, _to!);
    if (!mounted) return;
    setState(() => _busy = false);
    if (failure == null) {
      AppToast.show(context, message: added);
      Navigator.of(context).pop(true);
    } else {
      AppToast.show(context, message: failure.localizedMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<TimesCubit>();
    final state = cubit.state;
    final from = _from;
    final to = _to;
    final bookings = from == null || to == null
        ? const LeaveBookings()
        : state.bookingsIn(from, to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        if (_adding)
          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: DateField(
                  caption: 'times_leave_from'.tr(),
                  date: from,
                  hasError: _datesChecked && from == null,
                  onTap: () => _pickFrom(cubit),
                ),
              ),
              Expanded(
                child: DateField(
                  caption: 'times_leave_to'.tr(),
                  date: to,
                  hasError: _datesChecked && to == null,
                  onTap: () => _pickTo(cubit),
                ),
              ),
            ],
          ),
        if (!bookings.isEmpty) _alert(context, cubit, bookings),
        if (_adding)
          AppButton(
            label: 'times_leave_new'.tr(),
            onPressed: _busy ? () {} : () => _add(cubit),
          ),
      ],
    );
  }

  Widget _alert(
    BuildContext context,
    TimesCubit cubit,
    LeaveBookings bookings,
  ) {
    final colors = context.colors;
    final texts = context.texts;
    final format = AppFormat.of(context);
    final n = bookings.count;
    final appCount = bookings.app.length;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.neutralSoft)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(top: AppSpacing.s12),
        child: Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s12,
            children: [
              Text(
                widget.doctor.gender == Gender.female
                    ? 'times_leave_alert_female'.plural(
                        n,
                        args: [format.number(n)],
                      )
                    : 'times_leave_alert'.plural(n, args: [format.number(n)]),
                style: texts.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.danger,
                ),
              ),
              if (appCount > 0)
                _Group(
                  title: 'times_leave_app'.tr(),
                  color: colors.navy,
                  bookings: bookings.app,
                  children: [
                    if (_reasonStep) ...[
                      AppTextField(
                        label: 'cancel_reason_label'.tr(),
                        controller: _reason,
                        required: true,
                        maxLines: 3,
                        errorText: _reasonChecked && _reasonMissing
                            ? 'doctors_reason_missing'.tr()
                            : null,
                        onChanged: (_) => setState(() {}),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppButton(
                          label: 'times_leave_confirm'.tr(
                            namedArgs: {'count': format.number(appCount)},
                          ),
                          variant: AppButtonVariant.destructiveFilled,
                          size: AppButtonSize.small,
                          expand: false,
                          onPressed: _busy
                              ? () {}
                              : () => _confirmCancel(cubit),
                        ),
                      ),
                    ] else
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppButton(
                          label: 'times_leave_cancel'.tr(),
                          variant: AppButtonVariant.destructiveSoft,
                          size: AppButtonSize.small,
                          expand: false,
                          onPressed: () => setState(() => _reasonStep = true),
                        ),
                      ),
                  ],
                ),
              if (bookings.phone.isNotEmpty)
                _Group(
                  title: 'times_leave_phone'.tr(),
                  color: colors.phone,
                  bookings: bookings.phone,
                  children: [
                    Text(
                      'times_leave_phone_note'.tr(),
                      style: texts.caption.copyWith(color: colors.inkSoft),
                    ),
                  ],
                ),
              Text(
                'times_leave_note'.tr(),
                style: texts.caption.copyWith(color: colors.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «حجز من البرنامج» or «حجز بالتلفون»: one line per booking.
class _Group extends StatelessWidget {
  const _Group({
    required this.title,
    required this.color,
    required this.bookings,
    required this.children,
  });

  final String title;
  final Color color;
  final List<Appointment> bookings;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final format = AppFormat.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s2,
      children: [
        Text(
          title,
          style: texts.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        for (final a in bookings) ...[
          Text(
            'times_leave_row'.tr(
              namedArgs: {
                'date': format.date(a.at, withWeekday: true),
                'time': format.time(a.at),
                'name': a.patientName,
              },
            ),
            style: texts.body,
          ),
          // ASSUMPTION(design): the canvas runs the number on after the
          // name; on its own line it never breaks in two.
          if (a.isPhone && a.phone != null)
            Text(
              BidiIsolate.ltr(format.phone(a.phone!)),
              style: texts.caption.copyWith(color: context.colors.inkSoft),
            ),
        ],
        ...children,
      ],
    );
  }
}
