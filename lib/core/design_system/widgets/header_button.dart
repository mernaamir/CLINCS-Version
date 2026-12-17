import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';

/// A 44 × 44 button on the blue header: white icon on white at 14%
/// (canvas AppHeader bell, NestedHeader back).
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.iconSize = 22,
    this.badge,
    super.key,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final double iconSize;

  /// Drawn over the top end corner (the bell's unread count).
  final Widget? badge;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel,
    excludeSemantics: badge == null,
    child: Material(
      color: context.colors.headerControl,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: SizedBox.square(
          dimension: AppSizes.minTapTarget,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, size: iconSize, color: context.scheme.onPrimary),
              if (badge != null)
                PositionedDirectional(top: -3, end: -3, child: badge!),
            ],
          ),
        ),
      ),
    ),
  );
}
