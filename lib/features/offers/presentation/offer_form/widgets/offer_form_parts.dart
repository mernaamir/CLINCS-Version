import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/cubit/offer_form_state.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/widgets/offer_text.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/widgets/profile_media.dart';

class OfferFormCard extends StatelessWidget {
  const OfferFormCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: children,
      ),
    ),
  );
}

/// «كذا يشوفه المريض»: the clinic's logo and name, the offer's services
/// or text, and «خصم ٢٠٪».
class OfferFormPreview extends StatelessWidget {
  const OfferFormPreview({
    super.key,
    required this.branchLabel,
    required this.title,
    required this.percent,
  });

  final String branchLabel;
  final String title;
  final int? percent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final p = percent;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s12),
        child: Row(
          spacing: AppSpacing.s10,
          children: [
            const ImageTile(size: 44, icon: AppIcons.clinic),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s2,
                children: [
                  Text(
                    branchLabel,
                    style: texts.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (title.isNotEmpty)
                    Text(
                      title,
                      style: texts.caption.copyWith(color: colors.inkSoft),
                    ),
                ],
              ),
            ),
            if (p != null && p >= 1 && p <= 100)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.successSoft,
                  borderRadius: BorderRadius.circular(AppRadius.badge),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s2,
                  ),
                  child: Text(
                    'offers_preview_off'.tr(
                      namedArgs: {'percent': percentLabel(context, p)},
                    ),
                    style: texts.label.copyWith(
                      color: colors.success,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class OfferFormFooter extends StatelessWidget {
  const OfferFormFooter({super.key, required this.state, required this.onSave});

  final OfferFormState state;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.scheme.surface,
      border: Border(top: BorderSide(color: context.colors.line)),
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s6,
          children: [
            if (state.showErrors && state.hasFieldErrors)
              Semantics(
                liveRegion: true,
                child: Text(
                  'offers_save_blocked'.tr(),
                  style: context.texts.caption.copyWith(
                    color: context.colors.danger,
                  ),
                ),
              ),
            AppButton(
              label: state.saving ? 'common_loading'.tr() : 'offers_save'.tr(),
              disabledReason: state.saving ? 'common_loading'.tr() : null,
              showDisabledReason: false,
              onPressed: onSave,
            ),
          ],
        ),
      ),
    ),
  );
}
