import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_state.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/widgets/offers_list.dart';

/// «العروض» (canvas Offers, R31): the branch's offers with their state,
/// «+ عرض جديد» and «اطلب إعلان».
class OffersPage extends StatelessWidget {
  const OffersPage({
    required this.subtitle,
    required this.onNew,
    required this.onEdit,
    required this.onRequestAd,
    this.onRetry,
    super.key,
  });

  /// "[clinic] – [branch]".
  final String subtitle;
  final VoidCallback onNew;
  final ValueChanged<Offer> onEdit;
  final VoidCallback onRequestAd;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(title: 'more_offers_title'.tr(), subtitle: subtitle),
    body: BlocBuilder<OffersCubit, OffersState>(
      builder: (context, state) => switch (state.status) {
        LoadStatus.loading => const Padding(
          padding: EdgeInsets.all(AppSpacing.screenGutter),
          child: SkeletonList(),
        ),
        LoadStatus.failure => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenGutter),
          children: [
            EmptyState(
              icon: AppIcons.alert,
              title: state.failure.messageOrUnknown,
              actionLabel: 'common_retry'.tr(),
              onAction: onRetry ?? context.read<OffersCubit>().retry,
            ),
          ],
        ),
        LoadStatus.ready => OffersList(
          state: state,
          onNew: onNew,
          onEdit: onEdit,
          onRequestAd: onRequestAd,
        ),
      },
    ),
  );
}
