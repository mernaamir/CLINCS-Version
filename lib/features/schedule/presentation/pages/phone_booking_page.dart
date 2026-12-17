import 'dart:math';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_select.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_text_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/text/digits.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/cubit/schedule_cubit.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_parts.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/widgets/schedule_sheets.dart';

/// What the caller gave, kept when the start was taken first (R69).
final class PhoneDraft extends Equatable {
  const PhoneDraft({
    this.specialityId,
    this.name = '',
    this.day,
    this.month,
    this.year,
    this.phone = '',
    this.civilId = '',
  });

  final String? specialityId;
  final String name;
  final int? day;
  final int? month;
  final int? year;
  final String phone;
  final String civilId;

  @override
  List<Object?> get props => [
    specialityId,
    name,
    day,
    month,
    year,
    phone,
    civilId,
  ];
}

/// The start the form books, and what was typed before.
final class PhoneBookingArgs {
  const PhoneBookingArgs({
    required this.branchId,
    required this.doctor,
    required this.at,
    this.availabilityKnown = true,
    this.draft,
  });

  final String branchId;
  final Doctor doctor;
  final DateTime at;
  final bool availabilityKnown;
  final PhoneDraft? draft;
}

/// How the form closed. [draft] is set when the start was taken and the
/// clinic chose another time.
final class PhoneBookingResult {
  const PhoneBookingResult({this.draft});

  final PhoneDraft? draft;
}

/// «حجز بالتلفون» (R20, R69, canvas PhoneBooking): doctor, date and time
/// are set; the speciality only when the doctor has more than one; then
/// name, date of birth, Civil ID and phone number. Saved at once.
class PhoneBookingPage extends StatefulWidget {
  const PhoneBookingPage({required this.args, required this.now, super.key});

  final PhoneBookingArgs args;
  final DateTime Function() now;

  @override
  State<PhoneBookingPage> createState() => _PhoneBookingPageState();
}

class _PhoneBookingPageState extends State<PhoneBookingPage> {
  late final PhoneDraft _start = widget.args.draft ?? const PhoneDraft();
  late Speciality? _speciality = _initialSpeciality();
  late final _name = TextEditingController(text: _start.name);
  late final _phone = TextEditingController(text: _start.phone);
  late final _civilId = TextEditingController(text: _start.civilId);
  late int? _day = _start.day;
  late int? _month = _start.month;
  late int? _year = _start.year;
  Map<String, String> _errors = const {};
  String? _idempotencyKey;

  Doctor get _doctor => widget.args.doctor;

  Speciality? _initialSpeciality() {
    final specialities = widget.args.doctor.specialities;
    if (specialities.length == 1) return specialities.single;
    return specialities
        .where((item) => item.id == _start.specialityId)
        .firstOrNull;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _civilId.dispose();
    super.dispose();
  }

  PhoneDraft get _draft => PhoneDraft(
    specialityId: _speciality?.id,
    name: _name.text,
    day: _day,
    month: _month,
    year: _year,
    phone: _phone.text,
    civilId: _civilId.text,
  );

  Map<String, String> _validate(DateTime today) {
    final errors = <String, String>{};
    final required = 'phone_required'.tr();
    if (_doctor.specialities.isNotEmpty && _speciality == null) {
      errors['speciality'] = required;
    }
    if (_name.text.trim().isEmpty) errors['name'] = required;
    final day = _day;
    final month = _month;
    final year = _year;
    if (day == null && month == null && year == null) {
      errors['dob'] = required;
    } else if (day == null) {
      errors['dob'] = 'phone_pick_day'.tr();
    } else if (month == null) {
      errors['dob'] = 'phone_pick_month'.tr();
    } else if (year == null) {
      errors['dob'] = 'phone_pick_year'.tr();
    } else if (day > DateUtils.getDaysInMonth(year, month)) {
      // R20: 31 February, 29 February in a common year.
      errors['dob'] = 'phone_date_invalid'.tr();
    } else if (DateTime(year, month, day).isAfter(today)) {
      errors['dob'] = 'phone_date_future'.tr();
    }
    final phone = latinDigits(_phone.text);
    if (phone.isEmpty) {
      errors['phone'] = required;
    } else if (!RegExp(r'^\d{8}$').hasMatch(phone)) {
      errors['phone'] = 'phone_number_length'.tr();
    }
    final civilId = latinDigits(_civilId.text);
    if (civilId.isEmpty) {
      errors['civilId'] = required;
    } else if (!RegExp(r'^\d{12}$').hasMatch(civilId)) {
      errors['civilId'] = 'phone_civil_id_length'.tr();
    }
    return errors;
  }

  void _clear(String field) {
    _idempotencyKey = null;
    if (_errors.containsKey(field)) {
      setState(() => _errors = {..._errors}..remove(field));
    }
  }

  Future<void> _book() async {
    final cubit = context.read<ScheduleCubit>();
    if (cubit.state.busy) return;
    final today = dateOnly(widget.now());
    final errors = _validate(today);
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    FocusScope.of(context).unfocus();
    final name = _name.text.trim();
    final failure = await cubit.bookPhone(
      PhoneBookingRequest(
        branchId: widget.args.branchId,
        doctorId: _doctor.id,
        at: widget.args.at,
        speciality: _speciality,
        patientName: name,
        birthDate: DateTime(_year!, _month!, _day!),
        phone: latinDigits(_phone.text),
        civilId: latinDigits(_civilId.text),
        idempotencyKey: _idempotencyKey ??= _newIdempotencyKey(),
      ),
    );
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    if (failure == null) {
      AppToast.show(
        context,
        message: 'phone_booked'.tr(
          namedArgs: {
            'time': AppFormat.of(context).time(widget.args.at),
            'name': name,
          },
        ),
      );
      Navigator.of(context).pop(const PhoneBookingResult());
      return;
    }
    if (failure is ConflictFailure && failure.isSlotTaken) {
      final choice = await showSlotTaken(
        context,
        at: widget.args.at,
        doctor: _doctor,
      );
      if (!mounted) return;
      Navigator.of(context).pop(
        PhoneBookingResult(
          draft: choice == SlotTakenChoice.pickOther ? _draft : null,
        ),
      );
      return;
    }
    if (failure is ValidationFailure && _applyFieldErrors(failure)) return;
    if (failure.code == 'schedule_changed') {
      AppToast.show(context, message: 'phone_form_changed'.tr());
      return;
    }
    AppToast.show(
      context,
      message: failure is ConflictFailure
          ? 'phone_booking_conflict'.tr()
          : failure.localizedMessage,
    );
  }

  String _newIdempotencyKey() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  bool _applyFieldErrors(ValidationFailure failure) {
    final fields = {
      if (_doctor.specialities.isNotEmpty) 'specialityId': 'speciality',
      'name': 'name',
      'birthDate': 'dob',
      'civilId': 'civilId',
      'phone': 'phone',
    };
    final errors = {
      for (final entry in fields.entries)
        if (failure.fieldCodes.containsKey(entry.key))
          entry.value: 'phone_field_invalid'.tr(),
    };
    if (errors.isEmpty) return false;
    setState(() => _errors = errors);
    return true;
  }

  Future<void> _close() async {
    final cubit = context.read<ScheduleCubit>();
    if (cubit.state.busy ||
        !cubit.canCloseWithoutBooking ||
        !widget.args.availabilityKnown) {
      return;
    }
    if (cubit.state.branchId != widget.args.branchId ||
        cubit.state.doctorId != _doctor.id) {
      AppToast.show(context, message: 'phone_form_changed'.tr());
      return;
    }
    final failure = await cubit.closeSlot(widget.args.at);
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    AppToast.show(
      context,
      message:
          failure?.localizedMessage ??
          'phone_closed'.tr(
            namedArgs: {'time': AppFormat.of(context).time(widget.args.at)},
          ),
    );
    if (failure == null ||
        (failure is ConflictFailure && failure.isSlotTaken)) {
      Navigator.of(context).pop(const PhoneBookingResult());
    }
  }

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final at = widget.args.at;
    final busy = context.select((ScheduleCubit cubit) => cubit.state.busy);
    final canClose =
        context.read<ScheduleCubit>().canCloseWithoutBooking &&
        widget.args.availabilityKnown;
    final loading = busy ? 'common_loading'.tr() : null;
    return HeaderLayout(
      header: NestedHeader(
        title: 'phone_title'.tr(),
        subtitle: 'phone_subtitle'.tr(
          namedArgs: {
            'doctor': doctorTitle(context, _doctor),
            'date': format.date(at, withWeekday: true),
            'time': format.time(at),
          },
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        children: [
          if (!widget.args.availabilityKnown) ...[
            Text(
              'phone_check_availability'.tr(),
              style: context.texts.body.copyWith(color: context.colors.muted),
            ),
            const SizedBox(height: AppSpacing.s12),
          ],
          IgnorePointer(
            ignoring: busy,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.s16),
              decoration: BoxDecoration(
                color: context.scheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s16,
                children: [
                  if (_doctor.specialities.length > 1 ||
                      _errors.containsKey('speciality'))
                    _specialityField(context),
                  AppTextField(
                    label: 'phone_name'.tr(),
                    required: true,
                    controller: _name,
                    placeholder: 'phone_name_placeholder'.tr(),
                    textInputAction: TextInputAction.next,
                    readOnly: busy,
                    errorText: _errors['name'],
                    onChanged: (_) => _clear('name'),
                  ),
                  _birthDateField(context, format),
                  AppTextField(
                    label: 'phone_civil_id'.tr(),
                    required: true,
                    controller: _civilId,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    textDirection: TextDirection.ltr,
                    readOnly: busy,
                    errorText: _errors['civilId'],
                    onChanged: (_) => _clear('civilId'),
                  ),
                  AppTextField(
                    label: 'phone_number'.tr(),
                    required: true,
                    controller: _phone,
                    prefixText: '+965',
                    placeholder: '5000 0000',
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    readOnly: busy,
                    errorText: _errors['phone'],
                    onChanged: (_) => _clear('phone'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          AppButton(
            label: 'phone_book'.tr(),
            onPressed: _book,
            disabledReason: loading,
          ),
          const SizedBox(height: AppSpacing.s6),
          AppButton(
            label: 'phone_close'.tr(),
            variant: AppButtonVariant.tertiary,
            size: AppButtonSize.medium,
            onPressed: _close,
            disabledReason:
                loading ?? (canClose ? null : 'phone_close_unavailable'.tr()),
            showDisabledReason: !busy,
          ),
        ],
      ),
    );
  }

  Widget _specialityField(BuildContext context) {
    final colors = context.colors;
    final code = context.locale.languageCode;
    final error = _errors['speciality'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s6,
      children: [
        FieldLabel(label: 'phone_speciality'.tr(), required: true),
        Semantics(
          container: true,
          label: 'phone_speciality'.tr(),
          child: Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              for (final s in _doctor.specialities)
                Semantics(
                  inMutuallyExclusiveGroup: true,
                  checked: s == _speciality,
                  button: true,
                  child: Material(
                    color: s == _speciality
                        ? colors.primarySoft
                        : context.scheme.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      side: s == _speciality
                          ? BorderSide(
                              color: context.scheme.primary,
                              width: 1.5,
                            )
                          : BorderSide(
                              color: error != null
                                  ? colors.danger
                                  : colors.controlLine,
                            ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      onTap: () {
                        setState(() => _speciality = s);
                        _clear('speciality');
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSizes.minTapTarget,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s14,
                          ),
                          child: Align(
                            widthFactor: 1,
                            child: Text(
                              s.name.of(code),
                              style: context.texts.caption.copyWith(
                                color: s == _speciality
                                    ? context.scheme.primary
                                    : colors.ink,
                                fontWeight: s == _speciality
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (error != null) FieldError(error),
      ],
    );
  }

  Widget _birthDateField(BuildContext context, AppFormat format) {
    final error = _errors['dob'];
    final thisYear = widget.now().year;
    void set(void Function() change) {
      setState(change);
      _clear('dob');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s6,
      children: [
        FieldLabel(label: 'phone_birth_date'.tr(), required: true),
        Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              flex: 10,
              child: AppSelect<int>(
                placeholder: 'phone_day'.tr(),
                options: [for (var d = 1; d <= 31; d++) (d, format.number(d))],
                value: _day,
                hasError: error != null,
                onChanged: (v) => set(() => _day = v),
              ),
            ),
            Expanded(
              flex: 16,
              child: AppSelect<int>(
                placeholder: 'phone_month'.tr(),
                options: [for (var m = 1; m <= 12; m++) (m, format.month(m))],
                value: _month,
                hasError: error != null,
                onChanged: (v) => set(() => _month = v),
              ),
            ),
            Expanded(
              flex: 13,
              child: AppSelect<int>(
                placeholder: 'phone_year'.tr(),
                options: [
                  for (var y = thisYear; y >= thisYear - 100; y--)
                    (y, format.number(y)),
                ],
                value: _year,
                hasError: error != null,
                onChanged: (v) => set(() => _year = v),
              ),
            ),
          ],
        ),
        if (error != null) FieldError(error),
      ],
    );
  }
}
