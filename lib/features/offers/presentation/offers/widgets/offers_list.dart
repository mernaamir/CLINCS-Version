import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_state.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/widgets/offer_text.dart';

class OffersList extends StatelessWidget {
  const OffersList({
    super.key,
    required this.state,
    required this.onNew,
    required this.onEdit,
    required this.onRequestAd,
  });

  final OffersState state;
  final VoidCallback onNew;
  final ValueChanged<Offer> onEdit;
  final VoidCallback onRequestAd;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 24),
      children: [
        Text(
          'offers_intro'.tr(),
          style: texts.body.copyWith(color: context.colors.inkSoft),
        ),
        const SizedBox(height: AppSpacing.s14),
        Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: AppButton(
                label: 'offers_new'.tr(),
                size: AppButtonSize.medium,
                disabledReason: state.busyId != null
                    ? 'common_loading'.tr()
                    : null,
                showDisabledReason: false,
                onPressed: onNew,
              ),
            ),
            Expanded(
              child: AppButton(
                label: 'offers_request_ad'.tr(),
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: onRequestAd,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s14),
        if (state.offers.isEmpty)
          EmptyState(icon: AppIcons.ad, title: 'offers_empty'.tr())
        else
          for (final offer in state.offers) ...[
            _OfferCard(offer: offer, state: state, onEdit: onEdit),
            const SizedBox(height: AppSpacing.cardGap),
          ],
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
    required this.state,
    required this.onEdit,
  });

  final Offer offer;
  final OffersState state;
  final ValueChanged<Offer> onEdit;

  Future<void> _run(
    BuildContext context,
    Future<Failure?> Function() action,
    String done,
  ) async {
    final failure = await action();
    if (!context.mounted) return;
    AppToast.show(context, message: failure?.localizedMessage ?? done);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OffersCubit>();
    final colors = context.colors;
    final texts = context.texts;
    final status = offer.statusOn(cubit.today);
    final expired = status == OfferStatus.expired;
    final badge = offerStatus(status);
    final busy = state.busyId == offer.id;
    final disabled = state.busyId != null ? 'common_loading'.tr() : null;
    final title = offerTitle(context, offer, state.catalogue);
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s12,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s12,
                children: [
                  _PercentBadge(percent: offer.percent, muted: expired),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s2,
                      children: [
                        Text(
                          title,
                          style: texts.body.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          dateRange(context, offer.from, offer.to),
                          style: texts.caption.copyWith(color: colors.inkSoft),
                        ),
                        Text(
                          offer.booked == 0
                              ? 'offers_booked_none'.tr()
                              : 'offers_booked'.plural(
                                  offer.booked,
                                  args: [
                                    AppFormat.of(context).number(offer.booked),
                                  ],
                                ),
                          style: texts.caption.copyWith(color: colors.muted),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(label: badge.label, tone: badge.tone),
                ],
              ),
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s6,
                children: [
                  if (!expired) ...[
                    AppButton(
                      label: offer.paused
                          ? 'offers_resume'.tr()
                          : 'offers_pause'.tr(),
                      variant: AppButtonVariant.neutral,
                      size: AppButtonSize.small,
                      expand: false,
                      disabledReason: disabled,
                      showDisabledReason: false,
                      onPressed: () => _run(
                        context,
                        () => cubit.setPaused(offer, paused: !offer.paused),
                        offer.paused
                            ? 'offers_resumed'.tr()
                            : 'offers_paused'.tr(),
                      ),
                    ),
                    AppButton(
                      label: 'offers_edit'.tr(),
                      variant: AppButtonVariant.secondary,
                      size: AppButtonSize.small,
                      expand: false,
                      disabledReason: disabled,
                      showDisabledReason: false,
                      onPressed: () => onEdit(offer),
                    ),
                  ],
                  AppButton(
                    label: 'offers_delete'.tr(),
                    variant: AppButtonVariant.destructiveSoft,
                    size: AppButtonSize.small,
                    expand: false,
                    disabledReason: disabled,
                    showDisabledReason: false,
                    onPressed: () => _run(
                      context,
                      () => cubit.delete(offer),
                      'offers_deleted'.tr(),
                    ),
                  ),
                ],
              ),
              if (busy) Text('common_loading'.tr(), style: texts.caption),
            ],
          ),
        ),
      ),
    );
  }
}

/// «٢٠٪ خصم» in a 60 square (canvas Offers); grey once ended.
class _PercentBadge extends StatelessWidget {
  const _PercentBadge({required this.percent, required this.muted});

  final int percent;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = muted ? colors.muted : colors.navy;
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: muted ? colors.page : colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                percentLabel(context, percent),
                style: context.texts.title.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'offers_badge'.tr(),
                style: context.texts.label.copyWith(color: ink),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
