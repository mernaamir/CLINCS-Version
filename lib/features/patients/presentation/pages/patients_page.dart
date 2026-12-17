import 'dart:async';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_search_field.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/cubit/patients_cubit.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/cubit/patients_state.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/widgets/patient_card.dart';

/// «المرضى» (canvas Patients, R58): everyone who booked through the app at
/// the branch, by name, with a search by name or phone. Read only.
class PatientsPage extends StatefulWidget {
  const PatientsPage({required this.subtitle, this.onRetry, super.key});

  /// "[clinic] – [branch]".
  final String subtitle;
  final VoidCallback? onRetry;

  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<PatientsCubit>().refresh(fromServer: true));
  }

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(
      title: 'patients_title'.tr(),
      subtitle: widget.subtitle,
    ),
    body: BlocBuilder<PatientsCubit, PatientsState>(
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
              onAction: widget.onRetry ?? context.read<PatientsCubit>().retry,
            ),
          ],
        ),
        LoadStatus.ready => _Ready(state: state),
      },
    ),
  );
}

class _Ready extends StatelessWidget {
  const _Ready({required this.state});

  final PatientsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PatientsCubit>();
    final format = AppFormat.of(context);
    final shown = state.shown;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenGutter),
      children: [
        AppSearchField(
          placeholder: 'patients_search_placeholder'.tr(),
          clearLabel: 'patients_search_clear'.tr(),
          initialValue: state.query,
          onChanged: cubit.search,
        ),
        const SizedBox(height: AppSpacing.s14),
        if (state.hasNoPatients)
          EmptyState(
            icon: AppIcons.patients,
            title: 'patients_empty_title'.tr(),
            message: 'patients_empty_text'.tr(),
          )
        else if (state.hasNoMatch)
          EmptyState(
            icon: AppIcons.search,
            title: 'patients_no_match_title'.tr(),
            message: 'patients_no_match_text'.tr(),
            actionLabel: 'patients_search_clear'.tr(),
            onAction: () => cubit.search(''),
          )
        else ...[
          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    'patients_count'.plural(
                      shown.length,
                      args: [format.number(shown.length)],
                    ),
                    style: context.texts.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Text(
                'patients_sorted'.tr(),
                style: context.texts.caption.copyWith(
                  color: context.colors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s10),
          Semantics(
            container: true,
            label: 'patients_list_label'.tr(),
            child: Column(
              spacing: AppSpacing.s10,
              children: [for (final p in shown) PatientCard(patient: p)],
            ),
          ),
        ],
      ],
    );
  }
}
