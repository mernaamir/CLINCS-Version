import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_button.dart';

/// Header of every sub-page (canvas "NestedHeader"): back, title and an
/// optional second line. Back returns to the screen that opened the page,
/// not always to "More"; the caller decides, the default pops.
class NestedHeader extends StatelessWidget {
  const NestedHeader({
    required this.title,
    this.subtitle,
    this.onBack,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;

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
            HeaderIconButton(
              icon: AppIcons.back,
              iconSize: 20,
              semanticLabel: 'common_back'.tr(),
              onPressed: onBack ?? () => Navigator.maybePop(context),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.title.copyWith(color: onPrimary),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.caption.copyWith(
                        color: context.colors.onHeaderMuted,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
