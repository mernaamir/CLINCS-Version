import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';

/// One tab: its visible label, icon and an optional count badge.
@immutable
final class AppTabItem {
  const AppTabItem({required this.label, required this.icon, this.count = 0});

  final String label;
  final IconData icon;

  /// Shown only when above zero (R63). Already formatted for the language.
  final int count;
}

/// The bottom tab bar (canvas component "TabBar"): white, a hairline on top,
/// the active tab on a soft blue fill.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    required this.semanticLabel,
    this.countLabel,
    super.key,
  });

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// Names the navigation for screen readers ("Main navigation").
  final String semanticLabel;

  /// Formats a badge count in the interface language.
  final String Function(int count)? countLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.scheme.surface,
          border: Border(top: BorderSide(color: colors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.s8,
              AppSpacing.s6,
              AppSpacing.s8,
              AppSpacing.s12,
            ),
            child: Row(
              spacing: 4,
              children: [
                for (final (index, item) in items.indexed)
                  Expanded(
                    child: _TabButton(
                      item: item,
                      active: index == currentIndex,
                      countText: (countLabel ?? AppFormat.of(context).number)(
                        item.count,
                      ),
                      onTap: () => onSelect(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.active,
    required this.countText,
    required this.onTap,
  });

  final AppTabItem item;
  final bool active;
  final String countText;
  final VoidCallback onTap;

  /// Canvas: the badge sits 26 px from the tab's centre, on the end side.
  static const _badgeOffsetFromCentre = 26.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final foreground = active ? context.scheme.primary : colors.muted;
    final label = texts.label.copyWith(
      color: foreground,
      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
    );

    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? colors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.control),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s6,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.s2,
                      children: [
                        Center(
                          child: Icon(
                            item.icon,
                            size: AppSizes.tabIcon,
                            color: foreground,
                          ),
                        ),
                        Text(
                          item.label,
                          style: label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  if (item.count > 0)
                    PositionedDirectional(
                      top: 1,
                      end: constraints.maxWidth / 2 - _badgeOffsetFromCentre,
                      child: _Badge(text: countText),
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

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  static const _size = 18.0;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: _size, minHeight: _size),
    padding: const EdgeInsets.symmetric(horizontal: 5),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.colors.danger,
      borderRadius: BorderRadius.circular(_size / 2),
    ),
    child: Text(
      text,
      style: context.texts.micro.copyWith(
        color: context.scheme.onPrimary,
        height: 1,
      ),
    ),
  );
}
