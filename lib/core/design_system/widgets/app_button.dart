import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';

/// Button styles (plan §4 patterns, canvas):
/// - [primary]: filled blue, the one main action of a screen or sheet.
/// - [secondary]: blue on primarySoft.
/// - [neutral]: navy on neutralSoft (cancel, back, "open schedule").
/// - [outlined]: navy on white with a controlLine edge (PublishBar).
/// - [tertiary]: blue text only.
/// - [destructive]: red text only.
/// - [destructiveSoft]: red on dangerSoft (cancel an appointment).
/// - [success]: filled green, "Attended" and "Arrived" (canvas Today).
/// - [destructiveFilled]: filled red, inside a confirm sheet only.
enum AppButtonVariant {
  primary,
  secondary,
  neutral,
  outlined,
  tertiary,
  destructive,
  destructiveSoft,
  destructiveFilled,
  success,
}

/// Heights: [large] 50 (plan: primary), [medium] 44 (canvas control
/// height), [small] 36 with a 44 tap area (plan §11).
enum AppButtonSize { large, medium, small }

/// The app's button. A disabled button is never hidden and never dead
/// (plan §4): it keeps its size, turns grey, and a tap announces
/// [disabledReason], which also shows under it.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.disabledReason,
    this.showDisabledReason = true,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;

  /// When set, the button is disabled and this says why.
  final String? disabledReason;

  /// Show [disabledReason] under the button. Turn off when the screen
  /// shows it elsewhere (under a row of two buttons).
  final bool showDisabledReason;

  /// Fill the available width (default) or hug the label.
  final bool expand;

  bool get _enabled => disabledReason == null;

  @override
  Widget build(BuildContext context) {
    final button = _button(context);
    if (_enabled || !showDisabledReason) return button;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s6,
      children: [
        button,
        Text(
          disabledReason!,
          textAlign: TextAlign.center,
          style: context.texts.label.copyWith(
            color: context.colors.muted,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _button(BuildContext context) {
    final colors = context.colors;
    final scheme = context.scheme;
    final texts = context.texts;

    final (Color background, Color foreground) = !_enabled
        ? (_hasFill ? colors.neutralSoft : Colors.transparent, colors.disabled)
        : switch (variant) {
            AppButtonVariant.primary => (scheme.primary, scheme.onPrimary),
            AppButtonVariant.secondary => (colors.primarySoft, scheme.primary),
            AppButtonVariant.neutral => (colors.neutralSoft, colors.navy),
            AppButtonVariant.outlined => (scheme.surface, colors.navy),
            AppButtonVariant.tertiary => (Colors.transparent, scheme.primary),
            AppButtonVariant.destructive => (Colors.transparent, colors.danger),
            AppButtonVariant.destructiveSoft => (
              colors.dangerSoft,
              colors.danger,
            ),
            AppButtonVariant.destructiveFilled => (
              colors.danger,
              scheme.onPrimary,
            ),
            AppButtonVariant.success => (colors.success, scheme.onPrimary),
          };

    final (double height, TextStyle text, double iconSize) = switch (size) {
      AppButtonSize.large => (AppSizes.primaryButton, texts.bodyLarge, 20),
      AppButtonSize.medium => (AppSizes.minTapTarget, texts.body, 18),
      AppButtonSize.small => (36, texts.caption, 16),
    };

    final style = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(background),
      foregroundColor: WidgetStatePropertyAll(foreground),
      overlayColor: WidgetStatePropertyAll(
        _enabled ? foreground.withValues(alpha: 0.08) : Colors.transparent,
      ),
      minimumSize: WidgetStatePropertyAll(
        Size(expand ? double.infinity : 0, height),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(AppRadius.control),
          ),
          side: variant == AppButtonVariant.outlined && _enabled
              ? BorderSide(color: colors.controlLine)
              : BorderSide.none,
        ),
      ),
      textStyle: WidgetStatePropertyAll(
        text.copyWith(fontWeight: FontWeight.w600),
      ),
      // Small buttons still get a 44+ tap area.
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      splashFactory: _enabled ? null : NoSplash.splashFactory,
    );

    final content = icon == null
        ? Text(label, textAlign: TextAlign.center)
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s6,
            children: [
              Icon(icon, size: iconSize),
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    return Semantics(
      enabled: _enabled,
      hint: disabledReason,
      child: TextButton(
        style: style,
        onPressed: _enabled ? onPressed : () => _explain(context),
        child: content,
      ),
    );
  }

  bool get _hasFill => switch (variant) {
    AppButtonVariant.tertiary || AppButtonVariant.destructive => false,
    _ => true,
  };

  void _explain(BuildContext context) {
    SemanticsService.sendAnnouncement(
      View.of(context),
      disabledReason!,
      Directionality.of(context),
    );
  }
}
