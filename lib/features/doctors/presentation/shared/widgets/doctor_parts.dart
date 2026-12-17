import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';

/// A white section with a 16 title and an optional caption under it
/// (canvas DoctorForm, Times).
class FormSection extends StatelessWidget {
  const FormSection({
    required this.title,
    required this.children,
    this.subtitle,
    this.spacing = AppSpacing.s12,
    this.required = false,
    super.key,
  });

  final String title;

  /// A red star after the title (canvas Profile: «أوقات عمل العيادة *»).
  final bool required;
  final String? subtitle;
  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text.rich(
                  TextSpan(
                    text: title,
                    children: [
                      if (required)
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: context.colors.danger),
                        ),
                    ],
                  ),
                  style: context.texts.title.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (subtitle != null)
                Text(subtitle!, style: context.texts.caption),
            ],
          ),
          ...children,
        ],
      ),
    ),
  );
}

/// One choice of a single-choice list (canvas AddDoctor, LinkDoctor): 52
/// high, a ring that fills when chosen, blue edge and soft blue fill.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.caption,
    super.key,
  });

  final String label;
  final String? caption;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = context.scheme.primary;
    final radius = BorderRadius.circular(AppRadius.control);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: Material(
        color: selected ? colors.primarySoft : context.scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? primary : colors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s14,
                vertical: AppSpacing.s8,
              ),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.scheme.surface,
                      border: Border.all(
                        color: selected ? primary : colors.disabled,
                        width: selected ? 6 : 2,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: context.texts.bodyLarge.copyWith(
                            fontWeight: selected ? FontWeight.w600 : null,
                          ),
                        ),
                        if (caption != null)
                          Text(caption!, style: context.texts.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A service a doctor gives or not (canvas DoctorForm, LinkDoctor): navy
/// with «✓» when chosen, outlined otherwise.
class ServiceChip extends StatelessWidget {
  const ServiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(AppRadius.control);
    return Semantics(
      checked: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? colors.navy : context.scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? BorderSide.none
              : BorderSide(color: colors.controlLine),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            // Canvas 36; raised to the 44 tap target (ADR 0008).
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  if (selected)
                    Icon(
                      AppIcons.done,
                      size: 14,
                      color: context.scheme.onPrimary,
                    ),
                  Flexible(
                    child: Text(
                      label,
                      style: context.texts.caption.copyWith(
                        color: selected ? context.scheme.onPrimary : colors.ink,
                        fontWeight: selected ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
