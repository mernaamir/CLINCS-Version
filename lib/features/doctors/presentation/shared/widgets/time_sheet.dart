import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/segmented_control.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';

/// «إضافة وقت» (canvas AddTime, R21): starts every quarter hour, morning
/// or evening; the day's other starts are struck out. With [initial] it
/// changes that start instead. Resolves to the chosen minute.
Future<int?> showTimeSheet(
  BuildContext context, {
  required String dayName,
  required String? doctorName,
  required List<int> taken,
  int? initial,
}) => showAppSheet<int>(
  context: context,
  title: initial == null
      ? 'times_add_title'.tr(namedArgs: {'day': dayName})
      : 'times_edit_title'.tr(namedArgs: {'day': dayName}),
  subtitle: doctorName == null
      ? 'times_sheet_sub_new'.tr()
      : 'times_sheet_sub'.tr(namedArgs: {'name': doctorName}),
  builder: (_) => TimeSheetBody(taken: taken, initial: initial),
);

/// The same quarter-hour grid for any other time (canvas Profile: the
/// start and the end of an opening period). [action] names the button
/// given the picked time (null before).
Future<int?> showClockSheet(
  BuildContext context, {
  required String title,
  required String Function(String? time) action,
  String? subtitle,
  int? initial,
}) => showAppSheet<int>(
  context: context,
  title: title,
  subtitle: subtitle,
  builder: (_) =>
      TimeSheetBody(taken: const [], initial: initial, action: action),
);

/// The inside of [showTimeSheet]. Public for the goldens.
class TimeSheetBody extends StatefulWidget {
  const TimeSheetBody({
    required this.taken,
    this.initial,
    this.action,
    super.key,
  });

  final List<int> taken;
  final int? initial;

  /// The button's label, given the picked time (null before), instead of
  /// add or save; the note about booked times goes with it.
  final String Function(String? time)? action;

  @override
  State<TimeSheetBody> createState() => _TimeSheetBodyState();
}

class _TimeSheetBodyState extends State<TimeSheetBody> {
  static const _half = 12 * 60;

  late bool _pm = (widget.initial ?? 16 * 60) >= _half;
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    final action = widget.action;
    final start = _pm ? _half : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        SegmentedControl<bool>(
          semanticLabel: 'times_period'.tr(),
          options: [(false, 'time_am'.tr()), (true, 'time_pm'.tr())],
          selected: _pm,
          onChanged: (pm) => setState(() => _pm = pm),
        ),
        Semantics(
          container: true,
          label: 'times_grid'.tr(),
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.s6,
            crossAxisSpacing: AppSpacing.s6,
            childAspectRatio: 1.6,
            children: [
              for (var m = start; m < start + _half; m += 15)
                _TimeOption(
                  minute: m,
                  taken: m != widget.initial && widget.taken.contains(m),
                  selected: m == picked,
                  onTap: () => setState(() => _picked = m),
                ),
            ],
          ),
        ),
        if (action == null)
          Text('times_taken_note'.tr(), style: context.texts.caption),
        AppButton(
          label: action != null
              ? action(picked == null ? null : startLabel(context, picked))
              : picked == null
              ? 'doctors_add'.tr()
              : widget.initial == null
              ? 'times_add_button'.tr(
                  namedArgs: {'time': startLabel(context, picked)},
                )
              : 'times_save_button'.tr(
                  namedArgs: {'time': startLabel(context, picked)},
                ),
          disabledReason: picked == null ? 'times_pick'.tr() : null,
          onPressed: () => Navigator.of(context).pop(picked),
        ),
      ],
    );
  }
}

class _TimeOption extends StatelessWidget {
  const _TimeOption({
    required this.minute,
    required this.taken,
    required this.selected,
    required this.onTap,
  });

  final int minute;
  final bool taken;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    final style = context.texts.body.copyWith(
      color: selected
          ? context.scheme.onPrimary
          : taken
          ? colors.disabled
          : colors.ink,
      fontWeight: selected ? FontWeight.w600 : null,
      decoration: taken ? TextDecoration.lineThrough : null,
      decorationColor: colors.disabled,
    );
    return Semantics(
      button: !taken,
      selected: selected,
      enabled: !taken,
      label: startLabel(context, minute),
      excludeSemantics: true,
      child: Material(
        color: selected
            ? colors.navy
            : taken
            ? colors.page
            : context.scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected || taken
              ? BorderSide.none
              : BorderSide(color: colors.line),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: taken ? null : onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(startClock(context, minute), style: style),
            ),
          ),
        ),
      ),
    );
  }
}
