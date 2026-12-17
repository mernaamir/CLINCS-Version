import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';

/// Top of the sign-in, registration, deleted-account and no-branch screens
/// (canvas "AuthTop"): optional back, the language switch, and the logo.
/// The body rises 24 over its bottom edge (`HeaderLayout`).
class AuthTop extends StatelessWidget {
  const AuthTop({
    required this.languageCode,
    required this.onLanguageChanged,
    this.onBack,
    super.key,
  });

  /// `ar` or `en`: the selected side of the switch.
  final String languageCode;
  final ValueChanged<String> onLanguageChanged;

  /// Shows "Back" when set.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.scheme.onPrimary;
    final texts = context.texts;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 58),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 28,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Row(
                children: [
                  if (onBack != null) _BackButton(onPressed: onBack!),
                  const Spacer(),
                  _LanguageSwitch(
                    languageCode: languageCode,
                    onChanged: onLanguageChanged,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s2,
              children: [
                // ASSUMPTION(design): text logo from the canvas until the
                // official logo arrives (STATUS D-009). Canvas size 30.
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'UR',
                        style: TextStyle(color: context.colors.logoAccent),
                      ),
                      const TextSpan(text: 'CLINIC'),
                    ],
                  ),
                  textDirection: TextDirection.ltr,
                  style: texts.display.copyWith(
                    color: onPrimary,
                    fontSize: texts.display.fontSize! * 30 / 26,
                    height: 1.1,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  'auth_app_subtitle'.tr(),
                  style: texts.body.copyWith(
                    color: context.colors.onHeaderMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.scheme.onPrimary;
    return Material(
      color: context.colors.headerControl,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.s12,
              0,
              AppSpacing.s14,
              0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Icon(AppIcons.back, size: 18, color: onPrimary),
                Text(
                  'common_back'.tr(),
                  style: context.texts.body.copyWith(
                    color: onPrimary,
                    fontWeight: FontWeight.w500,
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

/// Canvas: a 3 px track in white at 14%; the selected language white with
/// navy text.
class _LanguageSwitch extends StatelessWidget {
  const _LanguageSwitch({required this.languageCode, required this.onChanged});

  final String languageCode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'auth_language_label'.tr(),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.headerControl,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageOption(
              label: 'language_arabic'.tr(),
              selected: languageCode == 'ar',
              onTap: () => onChanged('ar'),
            ),
            _LanguageOption(
              label: 'language_english'.tr(),
              selected: languageCode == 'en',
              onTap: () => onChanged('en'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? context.scheme.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.badge),
      child: InkWell(
        onTap: selected ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadius.badge),
        child: ConstrainedBox(
          // The canvas chip is ~30 high; 38 plus the 3 px track gives the
          // 44 tap target (plan §11).
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTapTarget,
            minHeight: AppSizes.minTapTarget - 6,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.texts.caption.copyWith(
                  color: selected
                      ? context.colors.navy
                      : context.scheme.onPrimary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
