import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_semantic_colors.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';

/// Colour pairs of a status badge (canvas). The feature picks the tone for
/// each status; the badge does not know statuses.
enum StatusTone {
  /// Navy on primarySoft: confirmed, starts later, new request.
  info,

  /// Green: attended, arrived, booked, active, open.
  success,

  /// Amber: needs attendance, waiting for the admin.
  warning,

  /// Red: cancelled, rejected, new emergency.
  danger,

  /// Grey: did not attend, deleted, ended, closed.
  neutral,

  /// Purple: phone booking (R68).
  phone,
}

extension StatusToneColors on StatusTone {
  /// The fill and the text colour of the tone.
  (Color, Color) colors(AppSemanticColors colors) => switch (this) {
    StatusTone.info => (colors.primarySoft, colors.navy),
    StatusTone.success => (colors.successSoft, colors.success),
    StatusTone.warning => (colors.warningSoft, colors.warning),
    StatusTone.danger => (colors.dangerSoft, colors.danger),
    StatusTone.neutral => (colors.neutralSoft, colors.muted),
    StatusTone.phone => (colors.phoneSoft, colors.phone),
  };
}

/// A short status label: radius 8, soft fill, text in the status colour.
/// A change of label or tone grows in from 0.9 in 150 ms (plan §9).
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.label, required this.tone, super.key});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (fill, ink) = tone.colors(context.colors);
    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.badge),
      switchInCurve: AppMotion.standard,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween(begin: 0.9, end: 1.0).animate(animation),
          child: child,
        ),
      ),
      child: Container(
        key: ValueKey((label, tone)),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s8,
          vertical: AppSpacing.s2,
        ),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.badge),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.texts.label.copyWith(color: ink),
        ),
      ),
    );
  }
}
