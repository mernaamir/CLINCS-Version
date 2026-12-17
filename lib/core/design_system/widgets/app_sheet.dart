import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';

/// Opens a bottom sheet (plan §4, canvas AppointmentSheet): radius 22 on
/// top, a drag handle, a 20 title with an optional second line, and a
/// close button at the end. Opens in 300 ms and closes in 200 ms over the
/// dim overlay (plan §9).
///
/// A [dismissible] sheet closes by dragging down, tapping the overlay or
/// the close button. Confirm sheets pass `false`: only their own buttons
/// close them (plan §4; the canvas prototype closes them on the overlay,
/// the plan wins on behaviour).
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  String? subtitle,
  Widget? lead,
  bool dismissible = true,
}) {
  // A toast about the last action would cover the sheet's buttons.
  ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
  final reduce = MediaQuery.disableAnimationsOf(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    showDragHandle: false,
    backgroundColor: context.scheme.surface,
    barrierColor: context.colors.overlay,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
    ),
    sheetAnimationStyle: AnimationStyle(
      duration: reduce ? Duration.zero : AppMotion.sheetOpen,
      reverseDuration: reduce ? Duration.zero : AppMotion.sheetClose,
      curve: AppMotion.emphasizedDecelerate,
      reverseCurve: AppMotion.emphasizedAccelerate,
    ),
    builder: (context) => PopScope(
      canPop: dismissible,
      child: AppSheetBody(
        title: title,
        subtitle: subtitle,
        lead: lead,
        showClose: dismissible,
        child: builder(context),
      ),
    ),
  );
}

/// The inside of a sheet. Public so the component gallery can show it
/// without opening a route.
class AppSheetBody extends StatelessWidget {
  const AppSheetBody({
    required this.title,
    required this.child,
    this.subtitle,
    this.lead,
    this.showClose = true,
    this.alert = false,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// Drawn above the title (canvas NotifPermission: the bell tile).
  final Widget? lead;
  final bool showClose;

  /// Announced as an alert dialog (confirm sheets).
  final bool alert;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          20,
          AppSpacing.s10,
          20,
          AppSpacing.s24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s14,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.sheetHandle,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              ?lead,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s2,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: texts.headline.copyWith(color: colors.ink),
                          ),
                        ),
                        if (subtitle != null)
                          Text(subtitle!, style: texts.caption),
                      ],
                    ),
                  ),
                  if (showClose) const _CloseButton(),
                ],
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Canvas: 36 × 36, radius 12, neutralSoft, a 16 X in muted; 44 to tap.
class _CloseButton extends StatelessWidget {
  const _CloseButton();

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'common_close'.tr(),
    excludeSemantics: true,
    child: SizedBox.square(
      dimension: AppSizes.minTapTarget,
      child: Center(
        child: Material(
          color: context.colors.neutralSoft,
          borderRadius: BorderRadius.circular(AppRadius.control),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.control),
            onTap: () => Navigator.maybePop(context),
            child: SizedBox.square(
              dimension: 36,
              child: Icon(
                AppIcons.close,
                size: 16,
                color: context.colors.muted,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
