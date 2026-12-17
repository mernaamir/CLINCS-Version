import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_parts.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_state.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/widgets/ad_request_form.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/widgets/ad_request_parts.dart';

/// «اطلب إعلان» (canvas AdRequest, R50): the form, the other ways to
/// ask, then «طلباتي».
class AdRequestPage extends StatefulWidget {
  const AdRequestPage({super.key});

  @override
  State<AdRequestPage> createState() => _AdRequestPageState();
}

class _AdRequestPageState extends State<AdRequestPage> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// «طلب جديد» under a declined request: back to an empty form on top.
  void _again() {
    context.read<AdsCubit>().again();
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: AppMotion.of(context, AppMotion.page),
        curve: AppMotion.standard,
      );
    }
  }

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(
      title: 'ads_title'.tr(),
      subtitle: 'more_offers_title'.tr(),
    ),
    body: BlocBuilder<AdsCubit, AdsState>(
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
              onAction: () => context.read<AdsCubit>().retry(),
            ),
          ],
        ),
        LoadStatus.ready => ListView(
          controller: _scroll,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 24),
          children: [
            if (state.sent)
              AdRequestSent(onAgain: _again)
            else
              AdRequestForm(key: ValueKey(state.formRevision), state: state),
            const SizedBox(height: AppSpacing.cardGap),
            FormSection(
              title: 'ads_mine'.tr(),
              spacing: AppSpacing.s10,
              children: [
                if (state.historyIncomplete)
                  Text('ads_history_incomplete'.tr(), style: context.texts.body)
                else if (state.requests.isEmpty)
                  Text(
                    'ads_none'.tr(),
                    style: context.texts.body.copyWith(
                      color: context.colors.inkSoft,
                    ),
                  ),
                for (final request in state.requests)
                  AdRequestCard(request: request, onAgain: _again),
              ],
            ),
          ],
        ),
      },
    ),
  );
}
