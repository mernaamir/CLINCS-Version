import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';

/// «ما في اتصال بالإنترنت» (plan §8): a thin warning strip above the tab
/// bar while the phone is offline. It announces itself to screen readers
/// and takes no taps: the screens keep showing what they have.
class OfflineBar extends StatelessWidget {
  const OfflineBar({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = 'error_network'.tr();
    return Semantics(
      liveRegion: true,
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 32),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s6,
          ),
          color: colors.warningSoft,
          child: Row(
            spacing: AppSpacing.s8,
            children: [
              Icon(AppIcons.offline, size: 16, color: colors.warning),
              Expanded(
                child: Text(
                  label,
                  style: context.texts.caption.copyWith(
                    color: colors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
