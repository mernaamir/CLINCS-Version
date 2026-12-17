import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/widgets/offer_text.dart';

/// «انرسل الطلب للإدارة» with «طلب جديد» (R50).
class AdRequestSent extends StatelessWidget {
  const AdRequestSent({required this.onAgain, super.key});

  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.successSoft,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            Row(
              spacing: AppSpacing.s8,
              children: [
                Icon(AppIcons.done, color: context.colors.success),
                Expanded(
                  child: Text(
                    'ads_sent'.tr(),
                    style: context.texts.title.copyWith(
                      color: context.colors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            AppButton(
              label: 'ads_new'.tr(),
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.medium,
              onPressed: onAgain,
            ),
          ],
        ),
      ),
    ),
  );
}

class AdRequestCard extends StatelessWidget {
  const AdRequestCard({
    required this.request,
    required this.onAgain,
    super.key,
  });

  final AdRequest request;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final format = AppFormat.of(context);
    final (label, tone) = switch (request.status) {
      AdStatus.pending => ('ads_status_new'.tr(), StatusTone.info),
      AdStatus.booked => ('ads_status_booked'.tr(), StatusTone.success),
      AdStatus.declined => ('ads_status_declined'.tr(), StatusTone.danger),
      AdStatus.unknown => ('ads_status_unknown'.tr(), StatusTone.info),
    };
    final from = request.bookedFrom;
    final to = request.bookedTo;
    final message = request.message;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s6,
          children: [
            Row(
              spacing: AppSpacing.s8,
              children: [
                Expanded(
                  child: Text(
                    request.type == AdType.banner
                        ? 'ads_banner'.tr()
                        : 'ads_most_searched'.tr(),
                    style: texts.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                StatusBadge(label: label, tone: tone),
              ],
            ),
            Text(
              'ads_asked'.tr(
                namedArgs: {
                  'period': dateRange(
                    context,
                    request.start,
                    request.end,
                    withYear: false,
                  ),
                  'weeks': 'ads_weeks_count'.plural(
                    request.weeks,
                    args: [format.number(request.weeks)],
                  ),
                },
              ),
              style: texts.caption.copyWith(color: colors.inkSoft),
            ),
            if (request.status == AdStatus.booked && from != null && to != null)
              Text(
                'ads_booked_period'.tr(
                  namedArgs: {
                    'period': dateRange(context, from, to, withYear: false),
                  },
                ),
                style: texts.caption.copyWith(
                  color: colors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (request.status == AdStatus.declined) ...[
              if (message != null)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'ads_admin_message'.tr(),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: ' $message'),
                    ],
                  ),
                  style: texts.caption.copyWith(color: colors.ink),
                ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                  label: 'ads_new'.tr(),
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  expand: false,
                  onPressed: onAgain,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
