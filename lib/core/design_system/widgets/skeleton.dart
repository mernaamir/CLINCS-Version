import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/grouped_card.dart';

/// One grey block in the shape of the content it stands for (plan §4,
/// canvas TodayLoading). Static: nothing repeats on its own (plan §9), so
/// no shimmer or pulse.
class SkeletonBlock extends StatelessWidget {
  const SkeletonBlock({
    required this.height,
    this.width,
    this.widthFactor,
    super.key,
  }) : assert(
         width == null || widthFactor == null,
         'Give a width or a width factor',
       );

  final double height;
  final double? width;

  /// Share of the available width (0–1), for text lines.
  final double? widthFactor;

  @override
  Widget build(BuildContext context) {
    final block = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.track,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    if (widthFactor == null) return block;
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: block,
    );
  }
}

/// Loading rows in the appointment-list shape: a time block, a name line
/// and a detail line. Screen readers hear "Loading" once.
class SkeletonList extends StatelessWidget {
  const SkeletonList({this.rows = 4, super.key});

  final int rows;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'common_loading'.tr(),
    liveRegion: true,
    child: ExcludeSemantics(
      child: GroupedCard(
        children: [
          for (var i = 0; i < rows; i++)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Row(
                spacing: AppSpacing.s14,
                children: [
                  const SkeletonBlock(width: 40, height: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s8,
                      children: [
                        SkeletonBlock(
                          height: 14,
                          widthFactor: i.isEven ? 0.6 : 0.42,
                        ),
                        SkeletonBlock(
                          height: 10,
                          widthFactor: i.isEven ? 0.85 : 0.7,
                        ),
                      ],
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
