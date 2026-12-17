import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';

/// A field that picks one of a list (canvas PhoneBooking date of birth:
/// day, month, year). Looks like `AppTextField`; the list opens in a
/// sheet titled [placeholder], the selected option ticked.
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    required this.placeholder,
    required this.options,
    required this.value,
    required this.onChanged,
    this.hasError = false,
    this.caption,
    super.key,
  });

  /// Shown while empty, and the sheet's title («الشهر»).
  final String placeholder;

  /// Value and visible label, in order.
  final List<(T, String)> options;
  final T? value;
  final ValueChanged<T> onChanged;

  /// Red edge: the group's error is drawn under the group.
  final bool hasError;

  /// A small line over the value, as the filters of «كل المواعيد» draw
  /// it («التخصص» over «كل التخصصات»).
  final String? caption;

  String? get _label {
    for (final (v, label) in options) {
      if (v == value) return label;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = _label;
    return Semantics(
      button: true,
      label: placeholder,
      value: label,
      excludeSemantics: true,
      child: Material(
        color: context.scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(
            color: hasError ? colors.danger : colors.controlLine,
            width: hasError ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.control),
          onTap: () => _open(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.field),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.s12,
                end: AppSpacing.s8,
              ),
              child: Row(
                spacing: AppSpacing.s6,
                children: [
                  Expanded(
                    child: caption == null
                        ? _value(context)
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                caption!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.texts.micro.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                              _value(context),
                            ],
                          ),
                  ),
                  Icon(AppIcons.expand, size: 18, color: colors.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _value(BuildContext context) {
    final label = _label;
    return Text(
      label ?? placeholder,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.texts.bodyLarge.copyWith(
        color: label == null ? context.colors.muted : context.colors.ink,
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final picked = await showAppSheet<T>(
      context: context,
      title: placeholder,
      builder: (context) => _OptionList<T>(options: options, value: value),
    );
    if (picked != null) onChanged(picked);
  }
}

class _OptionList<T> extends StatelessWidget {
  const _OptionList({required this.options, required this.value});

  final List<(T, String)> options;
  final T? value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (v, label) in options)
          Semantics(
            selected: v == value,
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.control),
              onTap: () => Navigator.of(context).pop(v),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minTapTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: context.texts.bodyLarge.copyWith(
                            color: v == value ? colors.navy : colors.ink,
                            fontWeight: v == value
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (v == value)
                        Icon(AppIcons.done, size: 18, color: colors.navy),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
