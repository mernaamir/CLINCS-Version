import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/domain/repositories/offer_repository.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/pages/ad_request_page.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/cubit/offer_form_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/pages/offer_form_args.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/pages/offer_form_page.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/pages/offers_page.dart';

/// «العروض» under the selected branch's name; the form and «اطلب إعلان»
/// open inside the More tab.
class ShellOffersPage extends StatefulWidget {
  const ShellOffersPage({super.key});

  @override
  State<ShellOffersPage> createState() => _ShellOffersPageState();
}

class _ShellOffersPageState extends State<ShellOffersPage> {
  static const _base = '${AppRoutes.more}/${AppRoutes.offers}';

  @override
  void initState() {
    super.initState();
    unawaited(context.read<OffersCubit>().open());
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OffersCubit>();
    Future<void> open(Offer? offer) async {
      final branchId = cubit.state.branchId;
      if (branchId == null) return;
      final saved = await context.push<Offer>(
        '$_base/${AppRoutes.offerForm}',
        extra: OfferFormArgs(
          branchId: branchId,
          catalogue: cubit.state.catalogue,
          offer: offer,
        ),
      );
      if (saved == null || !context.mounted) return;
      await cubit.saved(branchId: branchId);
      if (context.mounted) {
        AppToast.show(context, message: 'offers_saved'.tr());
      }
    }

    return OffersPage(
      subtitle: ShellHeader.labelOf(
        context,
        context.watch<BranchCubit>().state,
      ),
      onNew: () => open(null),
      onEdit: open,
      onRequestAd: () => context.push('$_base/${AppRoutes.adRequest}'),
      onRetry: context.read<BranchCubit>().state.selectedId == null
          ? context.read<BranchCubit>().load
          : null,
    );
  }
}

class ShellOfferFormPage extends StatelessWidget {
  const ShellOfferFormPage({required this.args, super.key});

  final OfferFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OfferFormCubit(
      sl<OfferRepository>(),
      branchId: args.branchId,
      offer: args.offer,
    ),
    child: OfferFormPage(
      catalogue: args.catalogue,
      branchLabel: ShellHeader.labelOf(
        context,
        context.watch<BranchCubit>().state,
      ),
      today: dateOnly(sl<Clock>().now()),
    ),
  );
}

/// «اطلب إعلان» for the selected branch.
class ShellAdRequestPage extends StatelessWidget {
  const ShellAdRequestPage({super.key});

  @override
  Widget build(BuildContext context) {
    final branchId = context.select(
      (BranchCubit cubit) => cubit.state.selectedId,
    );
    return BlocProvider(
      key: ValueKey(branchId),
      create: (_) {
        final cubit = sl<AdsCubit>();
        if (branchId != null) unawaited(cubit.load(branchId));
        return cubit;
      },
      child: const AdRequestPage(),
    );
  }
}
