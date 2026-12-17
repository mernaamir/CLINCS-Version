import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';

/// The blue header with the page body rising over its bottom edge: the body
/// starts 24 above the header's end, with rounded top corners (plan §3,
/// `AppRadius.headerEdge`).
class HeaderLayout extends StatelessWidget {
  const HeaderLayout({required this.header, required this.body, super.key});

  final Widget header;
  final Widget body;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.scheme.primary,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        Expanded(
          child: Transform.translate(
            offset: const Offset(0, -AppRadius.headerEdge),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.page,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.headerEdge),
                ),
              ),
              child: Padding(
                // Give back the overlap at the bottom so nothing hides.
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppRadius.headerEdge,
                ),
                child: body,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
