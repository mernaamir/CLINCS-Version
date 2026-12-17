import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/grouped_card.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';

/// The pages «المزيد» opens, in the order the canvas lists them.
enum MoreDestination {
  attendance,
  patients,
  allAppointments,
  doctors,
  times,
  clinicProfile,
  offers,
  settings,
}

/// «المزيد» (canvas More): the pages that are not opened every day, the
/// language, and log out (R72).
class MorePage extends StatelessWidget {
  const MorePage({
    required this.attendanceCount,
    required this.onOpen,
    required this.onSignOut,
    super.key,
  });

  /// Appointments waiting for attendance today, the badge on «الحضور».
  final int attendanceCount;
  final ValueChanged<MoreDestination> onOpen;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    (IconData, String, String) entry(MoreDestination d) => switch (d) {
      MoreDestination.attendance => (
        AppIcons.attendance,
        'attendance_title'.tr(),
        'more_attendance_desc'.tr(),
      ),
      MoreDestination.patients => (
        AppIcons.patients,
        'patients_title'.tr(),
        'more_patients_desc'.tr(),
      ),
      MoreDestination.allAppointments => (
        AppIcons.date,
        'shell_all_appointments'.tr(),
        'more_all_desc'.tr(),
      ),
      MoreDestination.doctors => (
        AppIcons.doctors,
        'more_doctors_title'.tr(),
        'more_doctors_desc'.tr(),
      ),
      MoreDestination.times => (
        AppIcons.time,
        'more_times_title'.tr(),
        'more_times_desc'.tr(),
      ),
      MoreDestination.clinicProfile => (
        AppIcons.clinic,
        'shell_clinic_profile'.tr(),
        'more_profile_desc'.tr(),
      ),
      MoreDestination.offers => (
        AppIcons.ad,
        'more_offers_title'.tr(),
        'more_offers_desc'.tr(),
      ),
      MoreDestination.settings => (
        AppIcons.settings,
        'shell_settings'.tr(),
        'more_settings_desc'.tr(),
      ),
    };
    // A short fixed list: built whole, so every row is always there.
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenGutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'more_subtitle'.tr(),
            style: texts.body.copyWith(color: colors.muted),
          ),
          const SizedBox(height: AppSpacing.s12),
          GroupedCard(
            children: [
              for (final d in MoreDestination.values)
                _MoreRow(
                  icon: entry(d).$1,
                  title: entry(d).$2,
                  description: entry(d).$3,
                  badge: d == MoreDestination.attendance && attendanceCount > 0
                      ? AppFormat.of(context).number(attendanceCount)
                      : null,
                  onTap: () => onOpen(d),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          const _LanguageCard(),
          const SizedBox(height: AppSpacing.s16),
          _SignOutRow(onTap: onSignOut),
        ],
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Semantics(
      button: true,
      label: title,
      hint: description,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s14,
              vertical: AppSpacing.s10,
            ),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: SizedBox.square(
                    dimension: 40,
                    child: Icon(icon, size: 20, color: colors.navy),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.s2,
                    children: [
                      Text(
                        title,
                        style: texts.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        description,
                        style: texts.caption.copyWith(color: colors.muted),
                      ),
                    ],
                  ),
                ),
                if (badge != null)
                  StatusBadge(label: badge!, tone: StatusTone.warning),
                Icon(AppIcons.forward, size: 20, color: colors.iconSoft),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «اللغة» with the two languages; the chosen one is navy with white text.
class _LanguageCard extends StatelessWidget {
  const _LanguageCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final code = context.locale.languageCode;
    Widget option(String languageCode, String label) {
      final selected = code == languageCode;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          excludeSemantics: true,
          label: label,
          child: Material(
            color: selected ? colors.navy : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.control),
              onTap: selected
                  ? null
                  : () => context.setLocale(Locale(languageCode)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minTapTarget,
                ),
                child: Center(
                  child: Text(
                    label,
                    style: context.texts.body.copyWith(
                      color: selected ? context.scheme.onPrimary : colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s10,
          children: [
            Semantics(
              header: true,
              child: Text(
                'auth_language_label'.tr(),
                style: context.texts.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Row(
              spacing: AppSpacing.s8,
              children: [
                option('ar', 'language_arabic'.tr()),
                option('en', 'language_english'.tr()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SignOutRow extends StatelessWidget {
  const _SignOutRow({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onTap != null;
    final color = enabled ? colors.danger : colors.disabled;
    return Semantics(
      button: true,
      enabled: enabled,
      hint: enabled ? null : 'common_loading'.tr(),
      excludeSemantics: true,
      label: 'more_sign_out'.tr(),
      child: Material(
        color: context.scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  Icon(AppIcons.signOut, size: 20, color: color),
                  Text(
                    'more_sign_out'.tr(),
                    style: context.texts.bodyLarge.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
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
