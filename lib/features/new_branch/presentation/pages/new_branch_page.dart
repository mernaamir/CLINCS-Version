import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_motion.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/widgets/branch_status.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/new_branch/domain/services/new_branch_steps.dart';
import 'package:urclinic_clinic_app/features/new_branch/presentation/cubit/new_branch_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_state.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/widgets/branch_data_section.dart';

/// «فرع جديد» (canvas NewBranch, NewBranchSend): a blank branch the clinic
/// fills in, then adds its doctors and their times, then sends for review
/// (R37). Needs a [ProfileCubit] of its own (the form) and a
/// [NewBranchCubit] (the steps) above it.
class NewBranchPage extends StatelessWidget {
  const NewBranchPage({
    required this.subtitle,
    required this.top,
    required this.onOpenProfile,
    required this.onOpenDoctors,
    required this.onOpenTimes,
    required this.onSent,
    super.key,
  });

  /// "[clinic] – [branch]", or the clinic's name before the branch exists.
  final String subtitle;

  /// The branch's status bar.
  final Widget top;

  /// Step 1's «تعديل».
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenDoctors;
  final VoidCallback onOpenTimes;

  /// The branch was sent for review or published.
  final VoidCallback onSent;

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(
      title: 'branch_new_title'.tr(),
      subtitle: subtitle.isEmpty ? null : subtitle,
    ),
    body: BlocConsumer<ProfileCubit, ProfileState>(
      // The steps count the branch's catalogue once the branch exists.
      listenWhen: (a, b) => a.branchId != b.branchId,
      listener: (context, state) {
        final id = state.branchId;
        if (id != null) context.read<NewBranchCubit>().load(id);
      },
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
              onAction: context.read<ProfileCubit>().retry,
            ),
          ],
        ),
        LoadStatus.ready => _Body(
          key: ValueKey(state.generation),
          state: state,
          top: top,
          onOpenProfile: onOpenProfile,
          onOpenDoctors: onOpenDoctors,
          onOpenTimes: onOpenTimes,
          onSent: onSent,
        ),
      },
    ),
  );
}

class _Body extends StatefulWidget {
  const _Body({
    required this.state,
    required this.top,
    required this.onOpenProfile,
    required this.onOpenDoctors,
    required this.onOpenTimes,
    required this.onSent,
    super.key,
  });

  final ProfileState state;
  final Widget top;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenDoctors;
  final VoidCallback onOpenTimes;
  final VoidCallback onSent;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  static const _texts = [
    ProfileField.nameAr,
    ProfileField.nameEn,
    ProfileField.addressAr,
    ProfileField.addressEn,
    ProfileField.phone,
    ProfileField.mapsUrl,
  ];

  late final _controllers = {
    for (final f in _texts) f: TextEditingController(text: _initial(f)),
  };

  /// Where each field sits, so a refused save scrolls to the first one.
  final _keys = {
    for (final f in ProfileField.form) f: GlobalKey(debugLabel: f),
  };

  String _initial(String field) {
    final p = widget.state.form;
    return switch (field) {
      ProfileField.nameAr => p.name.ar,
      ProfileField.nameEn => p.name.en,
      ProfileField.addressAr => p.address.ar,
      ProfileField.addressEn => p.address.en,
      ProfileField.phone => p.phone,
      ProfileField.mapsUrl => p.mapsUrl,
      _ => '',
    };
  }

  var _sending = false;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _reveal(String field) {
    final target = _keys[field]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: AppMotion.of(context, AppMotion.page),
      alignment: 0.1,
    );
  }

  Future<void> _save() async {
    final profile = context.read<ProfileCubit>();
    final failure = await profile.save(
      create: context.read<BranchCubit>().createBranch,
    );
    if (!mounted) return;
    switch (failure) {
      case null:
        AppToast.show(context, message: 'newbranch_saved'.tr());
      case ValidationFailure():
        final first = profile.state.gaps.keys.firstOrNull;
        if (first != null) _reveal(first);
      default:
        AppToast.show(context, message: failure.localizedMessage);
    }
  }

  Future<void> _send() async {
    final id = widget.state.branchId;
    if (_sending || id == null) return;
    final branches = context.read<BranchCubit>();
    if (branches.state.busy) return;
    setState(() => _sending = true);
    branches.select(id);
    final failure = await branches.sendForReview();
    if (!mounted) return;
    setState(() => _sending = false);
    if (failure == null) {
      final branch = branches.state.branches
          .where((b) => b.id == id)
          .firstOrNull;
      AppToast.show(context, message: submissionSuccessMessage(branch));
      widget.onSent();
      return;
    }
    AppToast.show(
      context,
      message: failure is ValidationFailure
          ? 'newbranch_send_incomplete'.tr()
          : submissionFailureMessage(failure),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final texts = context.texts;
    final colors = context.colors;
    final branch = context.select(
      (BranchCubit cubit) =>
          cubit.state.branches.where((b) => b.id == state.branchId).firstOrNull,
    );
    final pendingReview = branch?.reviewStatus == BranchReviewStatus.pending;
    final publishDirectly = branch?.submission == BranchSubmission.publish;
    final dataSaved =
        state.branchId != null &&
        saveGaps(state.saved, requireHours: false).isEmpty;
    final catalogue = context.watch<NewBranchCubit>().state.catalogue;
    final steps = newBranchSteps(dataSaved: dataSaved, catalogue: catalogue);
    return Column(
      children: [
        widget.top,
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 24),
            children: [
              Text(
                publishDirectly
                    ? 'newbranch_publish_intro'.tr()
                    : 'newbranch_intro'.tr(),
                style: texts.body.copyWith(color: colors.inkSoft),
              ),
              const SizedBox(height: AppSpacing.s14),
              _Steps(
                steps: steps,
                branchName: localName(context, state.saved.name),
                onOpenProfile: widget.onOpenProfile,
                onOpenDoctors: widget.onOpenDoctors,
                onOpenTimes: widget.onOpenTimes,
              ),
              if (!dataSaved) ...[
                const SizedBox(height: AppSpacing.cardGap),
                BranchDataSection(
                  state: state,
                  controllers: _controllers,
                  keys: _keys,
                  title: 'newbranch_data'.tr(),
                  phoneLabel: 'newbranch_phone'.tr(),
                  areaHint: 'newbranch_area_hint'.tr(),
                  mapsHint: 'newbranch_maps_hint'.tr(),
                  placeholders: {
                    ProfileField.nameAr: 'newbranch_ph_name_ar'.tr(),
                    ProfileField.nameEn: 'newbranch_ph_name_en'.tr(),
                    ProfileField.addressAr: 'newbranch_ph_address_ar'.tr(),
                    ProfileField.addressEn: 'newbranch_ph_address_en'.tr(),
                    ProfileField.phone: 'newbranch_ph_phone'.tr(),
                    ProfileField.mapsUrl: 'newbranch_ph_maps'.tr(),
                  },
                ),
                const SizedBox(height: AppSpacing.s6),
                Text(
                  'newbranch_data_note'.tr(),
                  style: texts.caption.copyWith(color: colors.inkSoft),
                ),
                const SizedBox(height: AppSpacing.s14),
                AppButton(
                  label: 'newbranch_save'.tr(),
                  onPressed: state.saving ? () {} : _save,
                ),
              ],
            ],
          ),
        ),
        _SendBar(
          ready: steps.ready,
          sending: _sending,
          publishDirectly: publishDirectly,
          pendingReview: pendingReview,
          onSend: _send,
          blocked:
              state.showErrors &&
              !dataSaved &&
              saveGaps(state.form, requireHours: false).isNotEmpty,
        ),
      ],
    );
  }
}

/// The three steps (canvas NewBranch «خطوات الفرع الجديد»).
class _Steps extends StatelessWidget {
  const _Steps({
    required this.steps,
    required this.branchName,
    required this.onOpenProfile,
    required this.onOpenDoctors,
    required this.onOpenTimes,
  });

  final NewBranchSteps steps;
  final String branchName;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenDoctors;
  final VoidCallback onOpenTimes;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final rows = [
      _StepRow(
        index: 1,
        title: 'newbranch_step_data'.tr(),
        status: steps.data,
        state: steps.data == StepStatus.done
            ? 'newbranch_data_done'.tr(namedArgs: {'name': branchName})
            : 'newbranch_data_todo'.tr(),
        action: steps.data == StepStatus.done ? 'newbranch_edit'.tr() : null,
        onAction: onOpenProfile,
      ),
      _StepRow(
        index: 2,
        title: 'newbranch_step_doctors'.tr(),
        status: steps.doctors,
        state: switch (steps.doctors) {
          StepStatus.locked => 'newbranch_doctors_locked'.tr(),
          StepStatus.todo => 'newbranch_doctors_todo'.tr(),
          StepStatus.done => 'newbranch_doctors_done'.tr(
            namedArgs: {
              'specialities': 'newbranch_specialities_count'.plural(
                steps.specialities,
                args: [format.number(steps.specialities)],
              ),
              'doctors': 'newbranch_doctors_count'.plural(
                steps.doctorCount,
                args: [format.number(steps.doctorCount)],
              ),
            },
          ),
        },
        action: switch (steps.doctors) {
          StepStatus.locked => null,
          StepStatus.todo => 'newbranch_continue'.tr(),
          StepStatus.done => 'newbranch_edit'.tr(),
        },
        onAction: onOpenDoctors,
      ),
      _StepRow(
        index: 3,
        title: 'newbranch_step_times'.tr(),
        status: steps.times,
        state: switch (steps.times) {
          StepStatus.locked => 'newbranch_times_locked'.tr(),
          StepStatus.todo => 'newbranch_times_todo'.tr(),
          StepStatus.done => 'newbranch_times_done'.tr(),
        },
        action: switch (steps.times) {
          StepStatus.locked => null,
          StepStatus.todo => 'newbranch_continue'.tr(),
          StepStatus.done => 'newbranch_edit'.tr(),
        },
        onAction: onOpenTimes,
      ),
    ];
    return Semantics(
      container: true,
      label: 'newbranch_steps_label'.tr(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0) Divider(height: 1, color: context.colors.line),
              row,
            ],
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.index,
    required this.title,
    required this.status,
    required this.state,
    required this.onAction,
    this.action,
  });

  final int index;
  final String title;
  final StepStatus status;
  final String state;
  final String? action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final done = status == StepStatus.done;
    final (fill, ink) = switch (status) {
      StepStatus.done => (colors.successSoft, colors.success),
      StepStatus.todo => (context.scheme.primary, context.scheme.onPrimary),
      StepStatus.locked => (colors.neutralSoft, colors.muted),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
              child: done
                  ? Icon(AppIcons.done, size: 16, color: ink)
                  : Text(
                      AppFormat.of(context).number(index),
                      style: texts.label.copyWith(color: ink),
                    ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: texts.body.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  state,
                  style: texts.caption.copyWith(
                    color: done ? colors.success : colors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          if (action != null)
            AppButton(
              label: action!,
              variant: AppButtonVariant.tertiary,
              size: AppButtonSize.small,
              expand: false,
              onPressed: onAction,
            ),
        ],
      ),
    );
  }
}

/// «إرسال للمراجعة» with its note; locked until the three steps are done.
class _SendBar extends StatelessWidget {
  const _SendBar({
    required this.ready,
    required this.sending,
    required this.publishDirectly,
    required this.pendingReview,
    required this.onSend,
    required this.blocked,
  });

  final bool ready;
  final bool sending;
  final bool publishDirectly;
  final bool pendingReview;
  final VoidCallback onSend;
  final bool blocked;

  @override
  Widget build(BuildContext context) {
    final disabledReason = sending
        ? 'common_loading'.tr()
        : pendingReview
        ? 'publish_review_title'.tr()
        : ready
        ? null
        : 'newbranch_send_locked'.tr();
    return DecoratedBox(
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
              if (blocked)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    'profile_save_blocked'.tr(),
                    style: context.texts.caption.copyWith(
                      color: context.colors.danger,
                    ),
                  ),
                ),
              AppButton(
                label: publishDirectly
                    ? 'publish_approved_action'.tr()
                    : 'newbranch_send'.tr(),
                onPressed: onSend,
                disabledReason: disabledReason,
                showDisabledReason: false,
              ),
              Text(
                disabledReason ??
                    (publishDirectly
                        ? 'newbranch_publish_note'.tr()
                        : 'newbranch_send_note'.tr()),
                textAlign: TextAlign.center,
                style: context.texts.caption.copyWith(
                  color: context.colors.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
