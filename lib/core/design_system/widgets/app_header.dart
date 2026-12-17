import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_button.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';

/// Padding of the blue header (canvas: 14 top, 16 sides, 38 bottom so the
/// body can rise 24 over it).
const headerPadding = EdgeInsetsDirectional.fromSTEB(
  AppSpacing.s16,
  AppSpacing.s14,
  AppSpacing.s16,
  38,
);

/// Header of the four main screens (canvas "AppHeader"): the branch name
/// opens "Choose branch", the bell shows the unread total and hides the
/// number at zero (R54).
class AppHeader extends StatelessWidget {
  const AppHeader({
    required this.branchName,
    required this.dateLabel,
    required this.unreadCount,
    required this.onBranchTap,
    required this.onNotificationsTap,
    this.countLabel,
    super.key,
  });

  final String branchName;

  /// Today's date, already formatted for the language.
  final String dateLabel;

  final int unreadCount;
  final VoidCallback onBranchTap;
  final VoidCallback onNotificationsTap;

  /// Formats the unread count in the interface language.
  final String Function(int count)? countLabel;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.scheme.onPrimary;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: headerPadding,
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: 'header_change_branch'.tr(),
                child: InkWell(
                  onTap: onBranchTap,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.minTapTarget,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          spacing: AppSpacing.s6,
                          children: [
                            Flexible(
                              child: Text(
                                branchName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                // ASSUMPTION(design): the canvas uses 16,
                                // which is off the type scale; title (17)
                                // matches NestedHeader.
                                style: context.texts.title.copyWith(
                                  color: onPrimary,
                                ),
                              ),
                            ),
                            Icon(AppIcons.expand, size: 18, color: onPrimary),
                          ],
                        ),
                        Text(
                          dateLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.caption.copyWith(
                            color: context.colors.onHeaderMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            HeaderIconButton(
              icon: AppIcons.notifications,
              semanticLabel: 'header_notifications'.tr(),
              onPressed: onNotificationsTap,
              badge: unreadCount > 0
                  ? _UnreadBadge(
                      text: (countLabel ?? AppFormat.of(context).number)(
                        unreadCount,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Canvas: 20 high, pill, red with a 2 px ring in the header blue.
class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.text});

  final String text;

  static const _size = 20.0;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: _size, minHeight: _size),
    padding: const EdgeInsets.symmetric(horizontal: 5),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.colors.danger,
      borderRadius: BorderRadius.circular(AppRadius.control),
      border: Border.all(color: context.scheme.primary, width: 2),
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
