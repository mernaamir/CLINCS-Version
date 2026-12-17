import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/auth_top.dart';

/// The frame of every auth screen (canvas page «الدخول والحساب»): AuthTop
/// on the primary colour, then a white sheet that rises 24 over it with
/// the title, the content and an optional footer pinned to the bottom.
/// Scrolls when the keyboard or large text needs the room.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.title,
    required this.children,
    this.subtitle,
    this.lead,
    this.footer,
    this.onBack,
    this.gap = 18,
    this.topPadding = 28,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Drawn above the title (the pending screen's clock tile).
  final Widget? lead;
  final List<Widget> children;

  /// Pinned under the content, after the free space.
  final Widget? footer;

  /// Shows "Back" in AuthTop (Register, ForgotPassword).
  final VoidCallback? onBack;
  final double gap;
  final double topPadding;

  static const _overlap = AppRadius.headerEdge;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final surface = context.scheme.surface;
    return Scaffold(
      // White under the sheet, so the sheet's rise leaves no gap.
      backgroundColor: surface,
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ColoredBox(
                    color: context.scheme.primary,
                    child: AuthTop(
                      languageCode: context.locale.languageCode,
                      onLanguageChanged: (code) =>
                          context.setLocale(Locale(code)),
                      onBack: onBack,
                    ),
                  ),
                  Expanded(
                    child: Transform.translate(
                      offset: const Offset(0, -_overlap),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(_overlap),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              20,
                              topPadding,
                              20,
                              // The sheet's rise leaves 24 of white below.
                              0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: gap,
                              children: [
                                ?lead,
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: AppSpacing.s6,
                                  children: [
                                    // ASSUMPTION(design): canvas 22 snaps to
                                    // headline (20); subtitle 13.5 to caption.
                                    Semantics(
                                      header: true,
                                      child: Text(title, style: texts.headline),
                                    ),
                                    if (subtitle != null)
                                      Text(subtitle!, style: texts.caption),
                                  ],
                                ),
                                ...children,
                                if (footer != null) ...[
                                  const Spacer(),
                                  footer!,
                                ],
                              ],
                            ),
                          ),
                        ),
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

/// Tone of an [AuthBanner].
enum AuthBannerTone { error, info }

/// A message above the form: red for a failed sign-in, blue for a session
/// that ended (canvas LoginFailed, SessionExpired). Announced once shown.
class AuthBanner extends StatelessWidget {
  const AuthBanner({required this.message, required this.tone, super.key});

  final String message;
  final AuthBannerTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (fill, ink, icon) = switch (tone) {
      AuthBannerTone.error => (
        colors.dangerSoft,
        colors.danger,
        AppIcons.alert,
      ),
      AuthBannerTone.info => (colors.primarySoft, colors.navy, AppIcons.locked),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s14,
          vertical: AppSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.control),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s10,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 2),
              child: Icon(icon, size: 18, color: ink),
            ),
            Expanded(
              child: Text(
                message,
                style: context.texts.caption.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A text link in the primary colour with a 44 tap area (canvas inline
/// links, 13.5/600).
class AuthLink extends StatelessWidget {
  const AuthLink({
    required this.label,
    required this.onTap,
    this.large = false,
    this.disabledReason,
    super.key,
  });

  final String label;
  final VoidCallback onTap;
  final String? disabledReason;

  /// Body size (14), as in the footer; otherwise caption.
  final bool large;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    enabled: disabledReason == null,
    hint: disabledReason,
    child: InkWell(
      onTap: disabledReason == null ? onTap : null,
      borderRadius: BorderRadius.circular(AppRadius.badge),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTapTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
          child: Align(
            widthFactor: 1,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              label,
              style: (large ? context.texts.body : context.texts.caption)
                  .copyWith(
                    color: disabledReason == null
                        ? context.scheme.primary
                        : context.colors.disabled,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The line under the sheet: a question and a link ("No account?
/// Register your clinic"), centred above a hairline.
class AuthFooter extends StatelessWidget {
  const AuthFooter({
    required this.question,
    required this.linkLabel,
    required this.onTap,
    super.key,
  });

  final String question;
  final String linkLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.neutralSoft)),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.s8),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s6,
        children: [
          Text(
            question,
            style: context.texts.body.copyWith(color: context.colors.muted),
          ),
          AuthLink(label: linkLabel, onTap: onTap, large: true),
        ],
      ),
    ),
  );
}
